import 'dart:async';
import '../../../core/models/ride_point_model.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../providers/base_controller.dart';
import '../models/ride_engine_model.dart';
import '../models/route_model.dart';
import '../models/active_ride_draft.dart';
import '../repositories/ride_repository.dart';
import '../services/statistics_engine.dart';
import '../../../core/notifications/services/notification_service.dart';

// ---------------------------------------------------------------------------
// Ride State Machine
// ---------------------------------------------------------------------------
enum RideState {
  idle,
  preparing,
  starting,
  active,
  paused,
  stopping,
  completed,
  failed,
}

// GPS signal quality categories
enum GpsSignalStatus { good, fair, poor, noSignal }

// ---------------------------------------------------------------------------
// GPS Filter Configuration
// ---------------------------------------------------------------------------
class _GpsFilter {
  // Maximum acceptable horizontal accuracy (metres)
  static const double maxAccuracyMeters = 50.0;
  // Minimum movement before we count a new distance sample (metres)
  static const double minMovementMeters = 3.0;
  // Stale-point cut-off: reject points older than this (seconds)
  static const int maxAgeSeconds = 10;
  // Impossible speed threshold: >300 km/h means a GPS glitch
  static const double maxSpeedKmh = 300.0;
  // Impossible jump: >2 km between consecutive samples is a glitch
  static const double maxJumpKm = 2.0;
}

// ---------------------------------------------------------------------------
// RideController
// ---------------------------------------------------------------------------
class RideController extends BaseController {
  RideController(this.repository, this.locationService) {
    loadHistory();
  }

  final RideRepository repository;
  final LocationService locationService;

  // ── Subscriptions / timers ─────────────────────────────────────────────
  StreamSubscription<RidePointModel>? _locationSub;
  Timer? _clockTimer;

  // ── In-memory ride data ────────────────────────────────────────────────
  final List<RoutePoint> _points = [];
  final List<RideEngineModel> rides = [];

  // ── Ride State (named rideState to avoid conflict with BaseController.state) ──
  bool _isDisposed = false;
  RideState _rideState = RideState.idle;
  RideState get rideState => _rideState;

  // ── Timing ────────────────────────────────────────────────────────────
  DateTime? _startedAt;
  DateTime? _pausedAt;
  Duration _pausedTotal = Duration.zero;

  // ── Metrics ───────────────────────────────────────────────────────────
  double _distanceKm = 0.0;
  double _maxSpeedKmh = 0.0;
  double _lastAccuracyM = 0.0;
  RidePointModel? _lastPoint;

  // ── Ride metadata ─────────────────────────────────────────────────────
  String _rideMode = 'solo';
  String _origin = '';
  String _destination = '';

  // ── Error ─────────────────────────────────────────────────────────────
  String? rideError;

  // ── Authenticated user ID (set by AuthController callback) ─────────────
  String _currentUserId = 'user_guest';
  Future<void> _draftWrite = Future<void>.value();

  /// Updates the authenticated user ID used for notifications.
  /// Call from AuthController.onUserChanged via main.dart.
  void setUserId(String userId) {
    final next = userId.isNotEmpty ? userId : 'user_guest';
    if (next == _currentUserId) return;
    _locationSub?.cancel();
    _clockTimer?.cancel();
    _points.clear();
    _startedAt = null;
    _lastPoint = null;
    _distanceKm = 0;
    _maxSpeedKmh = 0;
    _rideState = RideState.idle;
    selectedRide = null;
    rides.clear();
    _currentUserId = next;
    unawaited(loadHistory());
  }

  // ── Selected ride (for summary screen) ─────────────────────────────────
  RideEngineModel? selectedRide;

  // ── Convenience getters ────────────────────────────────────────────────
  bool get isIdle => _rideState == RideState.idle;
  bool get isTracking =>
      _rideState == RideState.active || _rideState == RideState.paused;
  bool get isRideActive => isTracking;
  bool get isPaused => _rideState == RideState.paused;
  bool get isCompleted => _rideState == RideState.completed;
  RideEngineModel? get currentRide => selectedRide;

  Duration get duration {
    if (_startedAt == null) return Duration.zero;
    final end = isPaused ? _pausedAt! : DateTime.now();
    final raw = end.difference(_startedAt!);
    return raw > _pausedTotal ? raw - _pausedTotal : Duration.zero;
  }

  double get distanceKm => _distanceKm;

  double get currentSpeedKmh => _points.isEmpty ? 0.0 : _points.last.speedKmh;

  double get averageSpeedKmh {
    if (_points.isEmpty || duration.inSeconds == 0) return 0.0;
    return _distanceKm / (duration.inSeconds / 3600.0);
  }

  double get maxSpeedKmh => _maxSpeedKmh;

  double get gpsAccuracyMeters => _lastAccuracyM;

  GpsSignalStatus get gpsSignalStatus {
    if (_lastAccuracyM == 0.0) return GpsSignalStatus.noSignal;
    if (_lastAccuracyM <= 15.0) return GpsSignalStatus.good;
    if (_lastAccuracyM <= 30.0) return GpsSignalStatus.fair;
    if (_lastAccuracyM <= 50.0) return GpsSignalStatus.poor;
    return GpsSignalStatus.noSignal;
  }

  String get gpsSignalLabel {
    switch (gpsSignalStatus) {
      case GpsSignalStatus.good:
        return 'GOOD';
      case GpsSignalStatus.fair:
        return 'FAIR';
      case GpsSignalStatus.poor:
        return 'POOR';
      case GpsSignalStatus.noSignal:
        return 'NO SIGNAL';
    }
  }

  List<RoutePoint> get recordedPoints => List.unmodifiable(_points);

  // ── History & Active Ride Recovery ──────────────────────────────────────
  Future<void> loadHistory() async {
    final owner = _currentUserId;
    final result = await repository.getAll();
    if (owner != _currentUserId) return;
    if (result.isSuccess && !_isDisposed) {
      rides
        ..clear()
        ..addAll(result.dataOrNull!.where((r) => r.userId == owner));
      notifyListeners();
    }
    if (!_isDisposed) await restoreActiveRideIfAny();
  }

  // ── Start ──────────────────────────────────────────────────────────────
  /// [mode] is 'solo' or 'group'.
  /// [origin] and [destination] are display names for the ride record.
  Future<void> startRide({
    String mode = 'solo',
    String origin = '',
    String destination = '',
  }) async {
    if (isTracking ||
        _rideState == RideState.stopping ||
        _rideState == RideState.starting ||
        _rideState == RideState.preparing) {
      return;
    }
    final owner = _currentUserId;

    _rideMode = mode;
    _origin = origin;
    _destination = destination;
    rideError = null;

    // Step 1 — Preparing: tell the UI we are about to acquire GPS
    _transition(RideState.preparing);

    // Step 2 — Get a valid first GPS fix
    _transition(RideState.starting);
    final firstResult = await locationService.getCurrentLocation();

    if (_isDisposed ||
        owner != _currentUserId ||
        _rideState != RideState.starting) {
      return;
    }
    if (firstResult.isFailure) {
      _fail('GPS unavailable: ${firstResult.errorOrNull!.message}');
      return;
    }

    final firstPoint = firstResult.dataOrNull!;
    if (!_isValidPoint(firstPoint, previous: null)) {
      _fail('Invalid GPS fix: coordinates failed validation.');
      return;
    }

    // Step 3 — Active
    _points.clear();
    _distanceKm = 0.0;
    _maxSpeedKmh = 0.0;
    _pausedTotal = Duration.zero;
    _lastPoint = null;
    _startedAt = DateTime.now();
    _transition(RideState.active);
    _recordPoint(firstPoint);
    await _draftWrite;

    NotificationService.instance.notifyRideEvent(
      title: 'Ride Started',
      body:
          '${_rideMode == 'group' ? 'Group' : 'Solo'} ride recording initiated.',
      rideId: 'ride-${_startedAt!.millisecondsSinceEpoch}',
      isCompleted: false,
      userId: _currentUserId,
    );

    // 1-second UI refresh timer
    _clockTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => notifyListeners(),
    );

    // Continuous GPS stream
    _locationSub = locationService.getLocationStream().listen(
      _onLocationUpdate,
      onError: (e) => _fail('GPS stream error: $e'),
    );
  }

  // ── Location update handler ────────────────────────────────────────
  void _onLocationUpdate(RidePointModel point) {
    if (_rideState != RideState.active) return; // ignore while paused/stopping

    _lastAccuracyM = point.accuracy;

    if (!_isValidPoint(point, previous: _lastPoint)) return;

    // Overspeed safety warning — fires when GPS speed exceeds 80 km/h.
    // Throttled to 30 seconds to prevent notification flood during sustained overspeed.
    if (point.speed > 80.0) {
      final rideId = 'ride-${_startedAt?.millisecondsSinceEpoch ?? 0}';
      NotificationService.instance.notifySafetyWarning(
        title: '⚠️ Overspeed Warning',
        body:
            'Speed ${point.speed.toStringAsFixed(0)} km/h exceeds safe urban limit.',
        rideId: rideId,
        userId: _currentUserId,
        cooldown: const Duration(seconds: 30),
      );
    }

    _recordPoint(point);
    notifyListeners();
  }

  // ── Record an accepted GPS point ───────────────────────────────────────
  void _recordPoint(RidePointModel point) {
    final rp = RoutePoint(
      latitude: point.latitude,
      longitude: point.longitude,
      speedKmh: point.speed,
      timestamp: point.timestamp,
      elevationMeters: 0,
      headingDegrees: point.heading,
      accuracyMeters: point.accuracy,
    );

    if (_lastPoint != null) {
      final gapKm = GeoUtils.calculateDistance(
        _lastPoint!.latitude,
        _lastPoint!.longitude,
        point.latitude,
        point.longitude,
      );

      // Only accumulate if movement exceeds the jitter threshold
      final gapMeters = gapKm * 1000;
      if (gapMeters >= _GpsFilter.minMovementMeters) {
        _distanceKm += gapKm;
      }
    }

    _points.add(rp);
    _lastPoint = point;
    _lastAccuracyM = point.accuracy;

    if (point.speed > _maxSpeedKmh) {
      _maxSpeedKmh = point.speed;
    }

    _persistActiveDraft();
  }

  // ── GPS point validation ───────────────────────────────────────────────
  bool _isValidPoint(
    RidePointModel point, {
    required RidePointModel? previous,
  }) {
    // 1. Basic coordinate bounds
    if (!point.isValid) return false;

    // 2. Accuracy threshold (0.0 means not reported — allow through)
    if (point.accuracy > _GpsFilter.maxAccuracyMeters &&
        point.accuracy != 0.0) {
      return false;
    }

    // 3. Speed sanity check
    if (point.speed > _GpsFilter.maxSpeedKmh) return false;

    // 4. Stale timestamp — reject points older than cut-off
    final ageMs = DateTime.now().millisecondsSinceEpoch - point.timestamp;
    if (ageMs > _GpsFilter.maxAgeSeconds * 1000) return false;

    if (previous != null) {
      // 5. Impossible location jump
      final jumpKm = GeoUtils.calculateDistance(
        previous.latitude,
        previous.longitude,
        point.latitude,
        point.longitude,
      );
      if (jumpKm > _GpsFilter.maxJumpKm) return false;

      // 6. Impossible speed jump (was stationary, now supersonic)
      if (previous.speed <= 5.0 && point.speed > 200.0) return false;
    }

    return true;
  }

  // ── Pause ──────────────────────────────────────────────────────────────
  void pauseRide() {
    if (_rideState != RideState.active) return;
    _pausedAt = DateTime.now();
    _transition(RideState.paused);
    _persistActiveDraft();
  }

  // ── Resume ─────────────────────────────────────────────────────────────
  void resumeRide() {
    if (_rideState != RideState.paused) return;
    if (_pausedAt != null) {
      _pausedTotal += DateTime.now().difference(_pausedAt!);
      _pausedAt = null;
    }
    _transition(RideState.active);
    _persistActiveDraft();
  }

  // ── Active Ride Draft Persistence & Cold-Start Recovery ─────────────────
  Future<void> _persistActiveDraft() async {
    if (_isDisposed || !isTracking || _startedAt == null) return;
    final draft = ActiveRideDraft(
      id: 'active_draft_${_currentUserId}_${_startedAt!.millisecondsSinceEpoch}',
      userId: _currentUserId,
      rideMode: _rideMode,
      origin: _origin,
      destination: _destination,
      startTime: _startedAt!,
      pausedTotal: _pausedTotal,
      isPaused: isPaused,
      pausedAt: _pausedAt,
      distanceKm: _distanceKm,
      maxSpeedKmh: _maxSpeedKmh,
      points: List.unmodifiable(_points),
    );
    _draftWrite = _draftWrite.then((_) async {
      await repository.saveActiveDraft(draft);
    });
    await _draftWrite;
  }

  Future<bool> restoreActiveRideIfAny() async {
    if (_isDisposed) return false;
    if (isTracking) return true;
    if (!isIdle) return false;

    final userId = _currentUserId;
    final result = await repository.getActiveDraft(userId);
    if (_isDisposed || userId != _currentUserId) return false;
    if (isTracking) return true;
    if (!isIdle || result.isFailure || result.dataOrNull == null) return false;

    final draft = result.dataOrNull!;
    if (draft.points.isEmpty) return false;

    _rideMode = draft.rideMode;
    _origin = draft.origin;
    _destination = draft.destination;
    _startedAt = draft.startTime;
    _pausedTotal = draft.pausedTotal;
    _pausedAt = draft.pausedAt;
    _distanceKm = draft.distanceKm;
    _maxSpeedKmh = draft.maxSpeedKmh;
    _points.clear();
    _points.addAll(draft.points);
    _lastPoint = RidePointModel(
      latitude: draft.points.last.latitude,
      longitude: draft.points.last.longitude,
      timestamp: draft.points.last.timestamp,
      speed: draft.points.last.speedKmh,
      heading: draft.points.last.headingDegrees,
      accuracy: draft.points.last.accuracyMeters,
    );
    _lastAccuracyM = draft.points.last.accuracyMeters;

    _transition(draft.isPaused ? RideState.paused : RideState.active);

    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => notifyListeners(),
    );

    _locationSub?.cancel();
    _locationSub = locationService.getLocationStream().listen(
      _onLocationUpdate,
      onError: (e) => _fail('GPS stream error: $e'),
    );

    NotificationService.instance.notifyRideEvent(
      title: 'Active Ride Recovered',
      body:
          'Resumed tracking ongoing ride (${_distanceKm.toStringAsFixed(1)} km).',
      rideId: 'ride-${_startedAt!.millisecondsSinceEpoch}',
      isCompleted: false,
      userId: _currentUserId,
    );

    notifyListeners();
    return true;
  }

  // ── Stop ───────────────────────────────────────────────────────────────
  Future<void> stopRide() async {
    if (!isTracking) return;
    final finalDuration = duration;
    final owner = _currentUserId;
    _transition(RideState.stopping);

    await _locationSub?.cancel();
    _locationSub = null;
    _clockTimer?.cancel();
    _clockTimer = null;

    final endTime = DateTime.now();
    if (_isDisposed || owner != _currentUserId) return;
    final avgSpeed = finalDuration.inSeconds == 0
        ? 0.0
        : _distanceKm / (finalDuration.inSeconds / 3600.0);

    final ride = RideEngineModel(
      id: 'ride-${_startedAt!.millisecondsSinceEpoch}',
      userId: _currentUserId,
      title:
          '${_rideMode == 'group' ? 'Group' : 'Solo'} Ride — ${_formatDateTime(_startedAt!)}',
      rideMode: _rideMode,
      origin: _origin,
      destination: _destination,
      vehicle: 'Unassigned',
      startTime: _startedAt!,
      endTime: endTime,
      duration: finalDuration,
      distanceKm: _distanceKm,
      averageSpeedKmh: avgSpeed,
      maxSpeedKmh: _maxSpeedKmh,
      elevationMeters: 0,
      caloriesBurned: StatisticsEngine.calculateCalories(
        _distanceKm,
        finalDuration,
      ),
      weather: 'Not recorded',
      routePoints: List.unmodifiable(_points),
      rideScore: StatisticsEngine.calculateRideScore(avgSpeed, _maxSpeedKmh, 0),
      status: RideStatus.completed,
    );

    final result = await repository.save(ride);
    if (_isDisposed || owner != _currentUserId) return;
    if (result.isFailure) {
      _fail('Failed to save ride: ${result.errorOrNull!.message}');
      return;
    }

    await _draftWrite;
    final cleared = await repository.clearActiveDraft(ride.userId);
    if (_isDisposed || owner != _currentUserId) return;
    if (cleared.isFailure) {
      _fail('Ride was saved, but its recovery draft could not be cleared.');
      return;
    }

    selectedRide = ride;
    rides.insert(0, ride);
    _transition(RideState.completed);

    NotificationService.instance.notifyRideEvent(
      title: 'Ride Completed',
      body:
          'Your ride (${ride.distanceKm.toStringAsFixed(1)} km, ${ride.duration.inMinutes} min) is ready.',
      rideId: ride.id,
      isCompleted: true,
      userId: _currentUserId,
    );
  }

  // ── Discard (cancel without saving) ────────────────────────────────────
  void discardRide() {
    _locationSub?.cancel();
    _locationSub = null;
    _clockTimer?.cancel();
    _clockTimer = null;
    _points.clear();
    _lastPoint = null;
    _rideState = RideState.idle;
    final userId = _currentUserId;
    _draftWrite = _draftWrite.then((_) async {
      await repository.clearActiveDraft(userId);
    });
    notifyListeners();
  }

  // ── Reset to idle (after viewing summary) ──────────────────────────────
  void resetToIdle() {
    _rideState = RideState.idle;
    rideError = null;
    notifyListeners();
  }

  void selectRide(RideEngineModel ride) {
    selectedRide = ride;
    notifyListeners();
  }

  // ── Internal helpers ───────────────────────────────────────────────────
  void _transition(RideState next) {
    _rideState = next;
    notifyListeners();
  }

  void _fail(String message) {
    rideError = message;
    _locationSub?.cancel();
    _locationSub = null;
    _clockTimer?.cancel();
    _clockTimer = null;
    _transition(RideState.failed);
    setState(ViewState.error);
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    return '${local.day}/${local.month}/${local.year} '
        '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _isDisposed = true;
    _locationSub?.cancel();
    _clockTimer?.cancel();
    super.dispose();
  }
}

// Expose GpsFilter constants for tests
class GpsFilter {
  static const double maxAccuracyMeters = _GpsFilter.maxAccuracyMeters;
  static const double minMovementMeters = _GpsFilter.minMovementMeters;
  static const int maxAgeSeconds = _GpsFilter.maxAgeSeconds;
  static const double maxSpeedKmh = _GpsFilter.maxSpeedKmh;
  static const double maxJumpKm = _GpsFilter.maxJumpKm;
}

// Keep old alias for any existing references
typedef RideLifecycle = RideState;
