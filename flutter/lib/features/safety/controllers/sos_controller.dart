import 'dart:async';
import 'package:flutter/foundation.dart';
import 'arrival_check_in.dart';
import 'handlebar_button.dart';
import '../../../providers/base_controller.dart';
import '../../../core/models/ride_point_model.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/shared_preferences_storage_service.dart';
import '../models/emergency_timeline.dart';
import '../models/emergency_contact_model.dart';
import '../models/sos_event_model.dart';
import '../repositories/emergency_repository.dart';
import '../services/emergency_call_service.dart';
import '../services/emergency_sms_service.dart';
import '../services/emergency_sync_service.dart';
import '../../../core/notifications/services/notification_service.dart';
import '../../../core/notifications/models/notification_type.dart';

enum SosState { idle, countdown, activeEmergency, cancelled, resolved, failed }

/// RiderMate 2.0 — Production SOS & Emergency System Controller
class SosController extends BaseController {
  final VoidCallback? onAccessorySos;
  final EmergencyRepository _repository;
  final EmergencyCallService _callService;
  final EmergencySmsService _smsService;
  final EmergencySyncService _syncService;
  final DeviceLocationService _locationService;
  final SharedPreferencesStorageService _storageService;

  late final arrivalCheckIn = ArrivalCheckInController(_storageService);

  late final handlebarButton = HandlebarButton(_storageService, () {
    if (sosState == SosState.countdown ||
        sosState == SosState.activeEmergency) {
      return;
    }
    triggerSos();
    onAccessorySos?.call();
  });

  SosState sosState = SosState.idle;
  int preferredCountdownSeconds = 5;
  int countdownSeconds = 5;
  Timer? _countdownTimer;
  Timer? _locationTrackingTimer;

  SosEventModel? currentSosEvent;
  EmergencyContact? primaryContact;
  List<EmergencyContact> contacts = [];
  final EmergencyTimeline timeline = EmergencyTimeline();

  bool _isDisposed = false;
  bool _openingChannel = false;
  bool _lastKnownFix = false;
  DateTime? _countdownStartedAt;
  String? _countdownRideId;
  int _session = 0;
  String _cachedUserId = 'user_guest';
  String _cachedUserName = 'Rider';

  SosController({
    this.onAccessorySos,
    EmergencyRepository? repository,
    EmergencyCallService? callService,
    EmergencySmsService? smsService,
    EmergencySyncService? syncService,
    DeviceLocationService? locationService,
    SharedPreferencesStorageService? storageService,
  }) : _repository = repository ?? SqliteEmergencyRepository(),
       _callService = callService ?? const EmergencyCallService(),
       _smsService = smsService ?? const EmergencySmsService(),
       _syncService =
           syncService ??
           EmergencySyncService(
             repository: repository ?? SqliteEmergencyRepository(),
           ),
       _locationService = locationService ?? const DeviceLocationService(),
       _storageService = storageService ?? SharedPreferencesStorageService() {
    _initUserAndContacts();
  }

  Future<void> _initUserAndContacts() async {
    final uid = await _storageService.getString('user_id');
    final uname = await _storageService.getString('user_name');
    if (uid != null && uid.isNotEmpty) _cachedUserId = uid;
    if (uname != null && uname.isNotEmpty) _cachedUserName = uname;

    final saved = int.tryParse(
      await _storageService.getString('sos_countdown_seconds') ?? '',
    );
    if (saved != null && [5, 10, 15].contains(saved)) {
      preferredCountdownSeconds = saved;
    }
    await arrivalCheckIn.load(_cachedUserId);
    await handlebarButton.load();
    await loadContacts();
  }

  String get currentUserId => _cachedUserId;
  String get currentUserName => _cachedUserName;

  /// Updates the cached user and reloads emergency contacts from SQLite.
  void refreshForUser(String userId) {
    final nextUser = userId.isNotEmpty ? userId : 'user_guest';
    if (_cachedUserId != nextUser) {
      _session++;
      _countdownTimer?.cancel();
      _locationTrackingTimer?.cancel();
      sosState = SosState.idle;
      currentSosEvent = null;
      contacts = [];
      primaryContact = null;
    }
    _cachedUserId = nextUser;
    unawaited(arrivalCheckIn.load(_cachedUserId));
    loadContacts();
  }

  /// Loads emergency contacts for the authenticated user from SQLite.
  Future<void> loadContacts() async {
    final user = _cachedUserId;
    final res = await _repository.getContacts(userId: user);
    if (res.isSuccess && res.data != null) {
      final primaryRes = await _repository.getPrimaryContact(userId: user);
      if (_isDisposed || user != _cachedUserId) return;
      contacts = res.data!;
      primaryContact = primaryRes.data;
      if (!_isDisposed) notifyListeners();
    }
  }

  Future<void> setCountdownSeconds(int value) async {
    if (![5, 10, 15].contains(value)) return;
    await _storageService.setString('sos_countdown_seconds', value.toString());
    preferredCountdownSeconds = value;
    if (!_isDisposed) notifyListeners();
  }

  /// Starts the configured emergency countdown.
  void triggerSos({
    String? rideId,
    double? rideDistanceKm,
    Duration? rideDuration,
  }) {
    if (sosState == SosState.countdown ||
        sosState == SosState.activeEmergency) {
      return;
    }

    currentSosEvent = null;
    sosState = SosState.countdown;
    _countdownStartedAt = DateTime.now();
    _countdownRideId = rideId;
    countdownSeconds = preferredCountdownSeconds;
    timeline.clear();
    timeline.logEvent(
      'SOS Triggered',
      'Manual trigger activated by rider',
      'sos_icon',
    );

    unawaited(
      NotificationService.instance.notify(
        title: 'RiderMate SOS',
        body: 'SOS countdown started. Open RiderMate to review or cancel.',
        type: NotificationType.emergency,
        route: '/sos/countdown',
      ),
    );

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isDisposed) {
        timer.cancel();
        return;
      }

      if (countdownSeconds > 1) {
        countdownSeconds--;
        notifyListeners();
      } else {
        timer.cancel();
        _activateEmergencyMode(
          rideId: rideId,
          rideDistanceKm: rideDistanceKm,
          rideDuration: rideDuration,
        );
      }
    });
    setState(ViewState.loading);
  }

  /// Triggers immediate SOS without waiting for countdown.
  void triggerImmediateSos({
    String? rideId,
    double? rideDistanceKm,
    Duration? rideDuration,
  }) {
    _countdownTimer?.cancel();
    _activateEmergencyMode(
      rideId: rideId,
      rideDistanceKm: rideDistanceKm,
      rideDuration: rideDuration,
    );
  }

  /// Cancels the SOS sequence during countdown.
  void cancelSos() {
    if (sosState != SosState.countdown) return;
    _countdownTimer?.cancel();
    _locationTrackingTimer?.cancel();

    final started = _countdownStartedAt;
    if (started != null) {
      final cancelled = SosEventModel(
        id: 'sos_${started.microsecondsSinceEpoch}',
        userId: _cachedUserId,
        rideId: _countdownRideId,
        status: SosStatus.cancelled,
        startedAt: started,
        cancelledAt: DateTime.now(),
        message: 'Rider cancelled SOS during the countdown.',
        contactAttempts: [],
      );
      currentSosEvent = cancelled;
      unawaited(_repository.saveSosEvent(cancelled));
    }

    sosState = SosState.cancelled;
    timeline.logEvent(
      'SOS Cancelled',
      'Rider cancelled false alarm',
      'cancel_icon',
    );
    setState(ViewState.initial);
    if (!_isDisposed) notifyListeners();
  }

  Future<void> _activateEmergencyMode({
    String? rideId,
    double? rideDistanceKm,
    Duration? rideDuration,
  }) async {
    if (sosState == SosState.activeEmergency) return;
    sosState = SosState.activeEmergency;
    currentSosEvent = null;
    setState(ViewState.loading);
    final session = ++_session;
    final fix = await _findLocation();
    await loadContacts();
    if (_isDisposed ||
        session != _session ||
        sosState != SosState.activeEmergency) {
      return;
    }

    final now = DateTime.now();
    final captured = fix.point == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(fix.point!.timestamp);
    _lastKnownFix = fix.cached;
    final event = SosEventModel(
      id: 'sos_${now.microsecondsSinceEpoch}',
      userId: _cachedUserId,
      rideId: rideId,
      status: SosStatus.active,
      latitude: fix.point?.latitude,
      longitude: fix.point?.longitude,
      accuracy: fix.point?.accuracy,
      locationTimestamp: captured ?? now,
      startedAt: now,
      contactAttempts: [],
      message: _smsService.buildEmergencyMessage(
        riderName: _cachedUserName,
        latitude: fix.point?.latitude,
        longitude: fix.point?.longitude,
        timestamp: now,
        locationTimestamp: captured,
        lastKnown: fix.cached,
        rideDistanceKm: rideDistanceKm,
        rideDuration: rideDuration,
      ),
    );
    currentSosEvent = event;
    await _repository.saveSosEvent(event);
    if (_isDisposed ||
        session != _session ||
        sosState != SosState.activeEmergency) {
      return;
    }
    timeline.logEvent(
      'Message prepared',
      fix.point == null ? 'Location unavailable' : 'Location pin included',
      'sms_icon',
    );
    _startLiveLocationTracking();
    setState(ViewState.success);
  }

  Future<({RidePointModel? point, bool cached})> _findLocation() async {
    try {
      final result = await _locationService.getCurrentLocation().timeout(
        const Duration(seconds: 5),
      );
      if (result.data != null) return (point: result.data, cached: false);
    } catch (_) {
      // Sharing remains available if the location request times out.
    }
    try {
      final point = await _locationService
          .getRecentLastKnownLocation(const Duration(minutes: 5))
          .timeout(const Duration(seconds: 1));
      return (point: point, cached: point != null);
    } catch (_) {
      return (point: null, cached: false);
    }
  }

  Future<String> openMissedCheckInDraft() async {
    final opened = await arrivalCheckIn.openMissedDraft((contactId) async {
      final index = contacts.indexWhere((contact) => contact.id == contactId);
      if (index == -1) return false;
      final result = await _smsService.sendSms(
        contacts[index].phoneNumber,
        'I missed my RiderMate arrival check-in. Please check in with me.',
      );
      return result.data == true;
    });
    return switch (opened) {
      true => 'Draft opened. Send it in your messaging app.',
      false => 'Could not open an SMS draft for the selected contact.',
      null => 'The check-in grace period is still active.',
    };
  }

  String _snapshotMessage() {
    final event = currentSosEvent!;
    final now = DateTime.now();
    final captured = event.locationTimestamp;
    final age = captured == null ? null : now.difference(captured);
    final usable =
        age != null && !age.isNegative && age <= const Duration(minutes: 5);
    return _smsService.buildEmergencyMessage(
      riderName: _cachedUserName,
      latitude: usable ? event.latitude : null,
      longitude: usable ? event.longitude : null,
      timestamp: now,
      locationTimestamp: usable ? captured : null,
      lastKnown:
          _lastKnownFix || (age != null && age > const Duration(seconds: 15)),
    );
  }

  Future<String> dispatchSmsOnly() => _openChannel(
    'SMS',
    (phone) => _smsService.sendSms(phone, _snapshotMessage()),
    'Draft opened. Send it in your messaging app.',
    'Could not open an SMS app.',
    requiresMessage: true,
  );

  Future<String> dispatchWhatsAppOnly() => _openChannel(
    'WhatsApp',
    (phone) => _smsService.sendWhatsApp(phone, _snapshotMessage()),
    'Chat opened. Send the message in WhatsApp.',
    'Could not open WhatsApp. Check that it is installed.',
    requiresMessage: true,
  );

  Future<String> dispatchCallOnly({String? overridePhone}) => _openChannel(
    'Call',
    _callService.placeCall,
    'Dialer opened. Place the call there.',
    'Could not open the phone dialer.',
    overridePhone: overridePhone,
  );

  Future<String> _openChannel(
    String channel,
    Future<Result<bool>> Function(String) launch,
    String opened,
    String failed, {
    bool requiresMessage = false,
    String? overridePhone,
  }) async {
    if (_openingChannel) return 'A sharing action is already opening.';
    if (requiresMessage && currentSosEvent == null) {
      return 'Preparing SOS. Try again in a moment.';
    }
    _openingChannel = true;
    try {
      final contact =
          primaryContact ?? (contacts.isEmpty ? null : contacts.first);
      final phone = overridePhone ?? contact?.phoneNumber;
      final eventId = currentSosEvent?.id;
      final outcome = phone == null
          ? 'Add a trusted contact in Safety Settings first.'
          : (await launch(phone)).data == true
          ? opened
          : failed;
      timeline.logEvent(channel, outcome, 'alert_icon');
      final event = currentSosEvent;
      if (event != null && event.id == eventId) {
        final updated = event.copyWith(
          contactAttempts: [...event.contactAttempts, '$channel: $outcome'],
        );
        currentSosEvent = updated;
        await _repository.updateSosEvent(updated);
      }
      if (!_isDisposed) notifyListeners();
      return outcome;
    } finally {
      _openingChannel = false;
    }
  }

  /// Starts live periodic GPS location tracking while emergency is active.
  void _startLiveLocationTracking() {
    _locationTrackingTimer?.cancel();
    _locationTrackingTimer = Timer.periodic(const Duration(seconds: 15), (
      _,
    ) async {
      if (sosState != SosState.activeEmergency ||
          currentSosEvent == null ||
          _isDisposed) {
        _locationTrackingTimer?.cancel();
        return;
      }

      final eventId = currentSosEvent!.id;
      try {
        final locRes = await _locationService.getCurrentLocation();
        if (_isDisposed ||
            sosState != SosState.activeEmergency ||
            currentSosEvent?.id != eventId) {
          return;
        }
        if (locRes.isSuccess && locRes.data != null) {
          final loc = locRes.data!;
          final updated = currentSosEvent!.copyWith(
            latitude: loc.latitude,
            longitude: loc.longitude,
            accuracy: loc.accuracy,
            locationTimestamp: DateTime.fromMillisecondsSinceEpoch(
              loc.timestamp,
            ),
          );
          _lastKnownFix = false;
          currentSosEvent = updated;
          await _repository.updateSosEvent(updated);
          _syncService.syncSosEvent(updated);
          timeline.logEvent(
            'Location Updated',
            'Lat: ${loc.latitude.toStringAsFixed(5)}, Lng: ${loc.longitude.toStringAsFixed(5)}',
            'refresh_icon',
          );
          if (!_isDisposed) notifyListeners();
        }
      } catch (_) {}
    });
  }

  /// Resolves the emergency ("I'm Safe").
  Future<void> resolveEmergency() async {
    if (sosState != SosState.activeEmergency) return;
    _session++;
    sosState = SosState.resolved;
    _locationTrackingTimer?.cancel();
    _countdownTimer?.cancel();

    if (currentSosEvent != null) {
      final resolvedEvent = currentSosEvent!.copyWith(
        status: SosStatus.completed,
        resolvedAt: DateTime.now(),
      );
      currentSosEvent = resolvedEvent;
      await _repository.updateSosEvent(resolvedEvent);
      await _syncService.syncSosEvent(resolvedEvent);
    }

    sosState = SosState.resolved;
    timeline.logEvent('Emergency Resolved', 'Rider marked safe', 'check_icon');
    setState(ViewState.initial);
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _countdownTimer?.cancel();
    _locationTrackingTimer?.cancel();
    handlebarButton.dispose();
    arrivalCheckIn.dispose();
    super.dispose();
  }
}
