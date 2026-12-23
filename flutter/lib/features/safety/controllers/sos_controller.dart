import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../services/sos_dispatch.dart';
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
  Timer? _receiptTimer;

  SosEventModel? currentSosEvent;
  EmergencyContact? primaryContact;
  List<EmergencyContact> contacts = [];
  final EmergencyTimeline timeline = EmergencyTimeline();

  bool _isDisposed = false;
  bool _openingChannel = false;
  final SosTransport transport;
  final String? Function(String)? vehicleFor;
  final String? Function(String)? nameFor;
  Map<String, dynamic> options = {};
  Map<String, dynamic> _snapshot = {};
  List<EmergencyContact> targets = [];
  late Future<({RidePointModel? point, bool cached})> _fix;
  String _id = '';
  bool dispatching = false;
  bool historyError = false;
  String outcome = '';
  bool get simulation => _snapshot['test'] != false;
  String get displayName => nameFor?.call(_cachedUserId) ?? _cachedUserName;
  String get preview => _smsService.alert(
    options['name'] == false ? 'A rider' : displayName,
    DateTime.now(),
    share: options['location'] != false,
    vehicle: options['vehicle'] == true
        ? vehicleFor?.call(_cachedUserId)
        : null,
  );
  Future<void> configure(String key, dynamic value) async {
    options = {'test': true, ...options, key: value};
    notifyListeners();
    await _storageService.setString(
      'sos_v1_$_cachedUserId',
      jsonEncode(options),
    );
  }

  Future<void> _settings(String user) async {
    final raw = await _storageService.getString('sos_v1_$user');
    if (user != _cachedUserId || _isDisposed) return;
    options = raw == null ? {'test': true} : jsonDecode(raw);
    preferredCountdownSeconds = options['seconds'] ?? 5;
    notifyListeners();
  }

  DateTime? _countdownStartedAt;
  String? _countdownRideId;
  int _session = 0;
  String _cachedUserId = 'user_guest';
  final String _cachedUserName = 'Rider';

  SosController({
    this.onAccessorySos,
    this.nameFor,
    this.vehicleFor,
    SosTransport? transport,
    EmergencyRepository? repository,
    EmergencyCallService? callService,
    EmergencySmsService? smsService,
    EmergencySyncService? syncService,
    DeviceLocationService? locationService,
    SharedPreferencesStorageService? storageService,
  }) : transport = transport ?? SosTransport(),
       _repository = repository ?? SqliteEmergencyRepository(),
       _callService = callService ?? const EmergencyCallService(),
       _smsService = smsService ?? const EmergencySmsService(),
       _syncService =
           syncService ??
           EmergencySyncService(
             repository: repository ?? SqliteEmergencyRepository(),
           ),
       _locationService =
           locationService ?? const DeviceLocationService(prompt: false),
       _storageService = storageService ?? SharedPreferencesStorageService() {
    _initUserAndContacts();
  }

  Future<void> _initUserAndContacts() async {
    final uid =
        await _storageService.getString('session_user_id') ??
        await _storageService.getString('user_id');
    if (_isDisposed) return;
    if (_bound) {
      await handlebarButton.load();
      return;
    }
    if (uid != null && uid.isNotEmpty && sosState == SosState.idle) {
      _cachedUserId = uid;
    }
    await _settings(_cachedUserId);
    await arrivalCheckIn.load(_cachedUserId);
    await handlebarButton.load();
    await loadContacts();
  }

  String get currentUserId => _cachedUserId;
  String get currentUserName => _cachedUserName;

  /// Updates the cached user and reloads emergency contacts from SQLite.
  bool _bound = false;
  void refreshForUser(String userId) {
    _bound = true;
    final nextUser = userId.isNotEmpty ? userId : 'user_guest';
    if (_cachedUserId != nextUser) {
      if (sosState == SosState.countdown) cancelSos();
      transport.disconnect();
      dispatching = false;
      options = {};
      targets = [];
      preferredCountdownSeconds = 5;
      _session++;
      _countdownTimer?.cancel();
      _receiptTimer?.cancel();
      sosState = SosState.idle;
      currentSosEvent = null;
      contacts = [];
      primaryContact = null;
    }
    _cachedUserId = nextUser;
    unawaited(_settings(nextUser));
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
    if (![0, 5, 10, 15].contains(value)) return;
    await configure('seconds', value);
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

    final start = DateTime.now();
    _id =
        'sos_${start.microsecondsSinceEpoch}_${Random.secure().nextInt(1 << 31)}';
    _snapshot = {
      ...options,
      'rider': displayName,
      'bike': vehicleFor?.call(_cachedUserId),
    };
    targets = List.unmodifiable(
      contacts.where((c) => c.userId == _cachedUserId),
    );
    _fix = _snapshot['location'] == false
        ? Future.value((point: null, cached: false))
        : _findLocation();
    currentSosEvent = SosEventModel(
      id: _id,
      userId: _cachedUserId,
      rideId: rideId,
      status: SosStatus.countdown,
      startedAt: start,
    );
    if (_repository is SqliteEmergencyRepository) {
      unawaited(_repository.saveSosEvent(currentSosEvent!));
    }
    unawaited(HapticFeedback.heavyImpact().catchError((Object _) {}));
    historyError = false;
    outcome = '';
    sosState = SosState.countdown;
    _countdownStartedAt = start;
    _countdownRideId = rideId;
    countdownSeconds = preferredCountdownSeconds;
    timeline.clear();
    timeline.logEvent(
      'SOS Triggered',
      'Manual trigger activated by rider',
      'sos_icon',
    );

    if (preferredCountdownSeconds == 0) {
      triggerImmediateSos(rideId: rideId);
      return;
    }
    final pending = _id;
    final duration = countdownSeconds;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_isDisposed || pending != _id || sosState != SosState.countdown) {
        timer.cancel();
        return;
      }

      if (DateTime.now().difference(start).inSeconds > duration + 3) {
        cancelSos();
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
    if (sosState == SosState.activeEmergency) return;
    if (sosState != SosState.countdown) {
      triggerSos(rideId: rideId);
      if (sosState != SosState.countdown) return;
    }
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
    _receiptTimer?.cancel();

    final started = _countdownStartedAt;
    if (started != null) {
      final cancelled = SosEventModel(
        id: _id,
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
    dispatching = true;
    setState(ViewState.loading);
    final session = ++_session;
    bool active() =>
        !_isDisposed &&
        session == _session &&
        sosState == SosState.activeEmergency;
    final dispatchDeadline = DateTime.now().add(const Duration(seconds: 9));
    final fix = await _fix;
    if (!active()) return;
    final point = fix.point;
    final captured = point == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(point.timestamp);
    final event = currentSosEvent!.copyWith(
      status: SosStatus.active,
      latitude: point?.latitude,
      longitude: point?.longitude,
      accuracy: point?.accuracy,
      locationTimestamp: captured,
      message: _smsService.alert(
        _snapshot['name'] == false ? 'A rider' : _snapshot['rider'],
        _countdownStartedAt!,
        lat: point?.latitude,
        lon: point?.longitude,
        captured: captured,
        share: _snapshot['location'] != false,
        vehicle: _snapshot['vehicle'] == true ? _snapshot['bike'] : null,
      ),
    );
    currentSosEvent = event;
    final flow = Dispatch(
      transport,
      _snapshot,
      targets,
      event.userId,
      event.id,
      event.message,
    );
    var timedOut = false;
    final saved = await _repository
        .saveSosEvent(event)
        .timeout(
          const Duration(milliseconds: 400),
          onTimeout: () {
            timedOut = true;
            return Result.success(event);
          },
        );
    if (!active()) return;
    historyError = timedOut || saved.isFailure;
    void record() {
      if (!active()) return;
      final row = event.copyWith(
        contactAttempts: [
          if (_snapshot['test'] != null) ...[
            dispatching ? 'Dispatching' : flow.outcome,
            ...flow.states.entries.map((e) => '${e.key}: ${e.value}'),
          ],
        ],
      );
      currentSosEvent = row;
      unawaited(
        _repository.updateSosEvent(row).then((r) {
          if (active() && r.isFailure) {
            historyError = true;
            notifyListeners();
          }
        }),
      );
      notifyListeners();
    }

    await flow.run(
      () => active() && DateTime.now().isBefore(dispatchDeadline),
      record,
    );
    if (!active()) return;
    dispatching = false;
    outcome = flow.outcome;
    record();
    setState(ViewState.initial);
    if (!simulation &&
        flow.states.values.any(
          (v) => ['Submitted', 'Outcome unknown', 'Sent'].contains(v),
        )) {
      var ticks = 0;
      _receiptTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
        if (!active() || ++ticks > 40) {
          timer.cancel();
          return;
        }
        final previous = currentSosEvent!;
        final next = await reconcile(previous);
        if (active() && currentSosEvent == previous) {
          currentSosEvent = next;
          if (next.contactAttempts.isNotEmpty) {
            outcome = next.contactAttempts.first;
          }
          notifyListeners();
        }
      });
    }
  }

  Future<SosEventModel> reconcile(SosEventModel event) async {
    final lines = [...event.contactAttempts];
    final wa = lines.indexWhere(
      (l) => RegExp(
        r'^WhatsApp: (Submitted|Sent|Outcome unknown|Attempting)$',
      ).hasMatch(l),
    );
    if (wa >= 0 && event.userId == _cachedUserId) {
      final state = await transport.status(event.userId, event.id);
      if (state != null) lines[wa] = 'WhatsApp: $state';
    }
    for (int i = 0; i < lines.length; i++) {
      final match = RegExp(
        r'^SMS (\d+): (Submitted|Sent|Delivery unknown|Attempting|Outcome unknown)$',
      ).firstMatch(lines[i]);
      if (match == null) continue;
      try {
        final status = await bridge.invokeMethod<String>('receipt', {
          'id': '${event.id}-${int.parse(match[1]!) - 1}',
        });
        if (status != null) lines[i] = 'SMS ${match[1]}: $status';
      } catch (_) {}
    }
    if (listEquals(lines, event.contactAttempts)) return event;
    if (lines.isNotEmpty &&
        !lines.first.startsWith('Interrupted') &&
        lines.any((l) => l.endsWith(': Failed'))) {
      lines[0] =
          lines.any(
            (l) => RegExp(
              r': (Initiated|Submitted|Sent|Delivered|Outcome unknown)$',
            ).hasMatch(l),
          )
          ? 'Partial failure'
          : 'Failed. No contact reached.';
    }
    final next = event.copyWith(contactAttempts: lines);
    if (event == currentSosEvent || event.id != currentSosEvent?.id) {
      await _repository.updateSosEvent(next);
    }
    return next;
  }

  Future<({RidePointModel? point, bool cached})> _findLocation() async {
    try {
      final result = await _locationService.getCurrentLocation().timeout(
        const Duration(milliseconds: 1200),
      );
      if (_recent(result.data)) return (point: result.data, cached: false);
    } catch (_) {
      // Sharing remains available if the location request times out.
    }
    try {
      final point = await _locationService
          .getRecentLastKnownLocation(const Duration(minutes: 5))
          .timeout(const Duration(milliseconds: 300));
      return (point: _recent(point) ? point : null, cached: true);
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

  bool _recent(RidePointModel? p) {
    if (p == null || !p.isValid) return false;
    final age = DateTime.now().millisecondsSinceEpoch - p.timestamp;
    return age >= 0 && age <= 300000;
  }

  String _snapshotMessage() => currentSosEvent!.message;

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
    if (dispatching || _snapshot['test'] == true) {
      return 'Manual handoff unavailable.';
    }
    if (_openingChannel) return 'A sharing action is already opening.';
    if (requiresMessage && currentSosEvent == null) {
      return 'Preparing SOS. Try again in a moment.';
    }
    _openingChannel = true;
    try {
      final contact =
          targets.where((c) => c.isPrimary).firstOrNull ??
          (targets.isEmpty ? primaryContact : targets.first);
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

  /// Resolves the emergency ("I'm Safe").
  Future<void> resolveEmergency() async {
    if (sosState != SosState.activeEmergency) return;
    if (dispatching) return;
    _session++;
    sosState = SosState.resolved;
    _receiptTimer?.cancel();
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
    _receiptTimer?.cancel();
    handlebarButton.dispose();
    arrivalCheckIn.dispose();
    super.dispose();
  }
}
