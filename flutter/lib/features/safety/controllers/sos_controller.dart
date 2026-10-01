import 'dart:async';
import '../../../providers/base_controller.dart';
import '../../../core/errors/result.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/services/location_service.dart';
import '../../../core/services/shared_preferences_storage_service.dart';
import '../../../core/services/database_service.dart';
import '../models/emergency_timeline.dart';
import '../models/emergency_contact_model.dart';
import '../models/sos_event_model.dart';
import '../repositories/emergency_repository.dart';
import '../services/emergency_call_service.dart';
import '../services/emergency_sms_service.dart';
import '../services/emergency_sync_service.dart';
import '../services/emergency_message_builder.dart';
import '../utils/phone_number_utils.dart';
import '../../../core/notifications/services/notification_service.dart';

enum SosState { idle, countdown, activeEmergency, cancelled, resolved, failed }

/// RiderMate 2.0 — Production SOS & Emergency System Controller
class SosController extends BaseController {
  final EmergencyRepository _repository;
  final EmergencyCallService _callService;
  final EmergencySmsService _smsService;
  final EmergencySyncService _syncService;
  final LocationService _locationService;
  final SharedPreferencesStorageService _storageService;

  SosState sosState = SosState.idle;
  int countdownSeconds = 5;
  Timer? _countdownTimer;
  Timer? _locationTrackingTimer;

  SosEventModel? currentSosEvent;
  EmergencyContact? primaryContact;
  List<EmergencyContact> contacts = [];
  final EmergencyTimeline timeline = EmergencyTimeline();

  bool _isDisposed = false;
  String _cachedUserId = 'user_guest';
  String _cachedUserName = 'Rider';
  bool _isUserExplicitlySet = false;
  bool isActionInProgress = false;

  SosController({
    EmergencyRepository? repository,
    EmergencyCallService? callService,
    EmergencySmsService? smsService,
    EmergencySyncService? syncService,
    LocationService? locationService,
    SharedPreferencesStorageService? storageService,
  })  : _repository = repository ?? SqliteEmergencyRepository(),
        _callService = callService ?? const EmergencyCallService(),
        _smsService = smsService ?? const EmergencySmsService(),
        _syncService = syncService ??
            EmergencySyncService(
              repository: repository ?? SqliteEmergencyRepository(),
            ),
        _locationService = locationService ?? const DeviceLocationService(),
        _storageService = storageService ?? SharedPreferencesStorageService() {
    _initUserAndContacts();
  }

  Future<void> _initUserAndContacts() async {
    final uid = (await _storageService.getString('user_id')) ??
        (await _storageService.getString('session_user_id'));
    final uname = await _storageService.getString('user_name');
    if (!_isUserExplicitlySet) {
      if (uid != null && uid.isNotEmpty) _cachedUserId = uid;
      if (uname != null && uname.isNotEmpty) _cachedUserName = uname;
    }

    await _refreshUserName();
    await loadContacts();
  }

  /// Attempts to fetch the real user profile name from SQLite if available.
  Future<void> _refreshUserName() async {
    if (_cachedUserId.isEmpty || _cachedUserId == 'user_guest') return;
    try {
      final db = await DatabaseService.instance.database;
      final rows = await db.query(
        'users',
        columns: ['full_name', 'username'],
        where: 'id = ?',
        whereArgs: [_cachedUserId],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        final fullName = rows.first['full_name'] as String?;
        if (fullName != null && fullName.trim().isNotEmpty) {
          _cachedUserName = fullName.trim();
          await _storageService.setString('user_name', _cachedUserName);
          return;
        }
        final username = rows.first['username'] as String?;
        if (username != null && username.trim().isNotEmpty) {
          _cachedUserName = username.trim();
          await _storageService.setString('user_name', _cachedUserName);
          return;
        }
      }
    } catch (_) {}
  }

  String get currentUserId => _cachedUserId;
  String get currentUserName => _cachedUserName;

  /// Updates the cached user and reloads emergency contacts from SQLite.
  void refreshForUser(String userId, {String? userName}) {
    _isUserExplicitlySet = true;
    _cachedUserId = userId.isNotEmpty ? userId : 'user_guest';
    if (userName != null && userName.isNotEmpty) {
      _cachedUserName = userName;
    } else {
      _refreshUserName();
    }
    loadContacts();
  }

  /// Loads emergency contacts for the authenticated user from SQLite.
  Future<void> loadContacts() async {
    if (!_isUserExplicitlySet && (_cachedUserId == 'user_guest' || _cachedUserId.isEmpty)) {
      final uid = (await _storageService.getString('user_id')) ??
          (await _storageService.getString('session_user_id'));
      if (uid != null && uid.isNotEmpty) {
        _cachedUserId = uid;
      }
    }
    final res = await _repository.getContacts(userId: _cachedUserId);
    if (res.isSuccess && res.data != null) {
      contacts = res.data!;
      final primaryRes = await _repository.getPrimaryContact(userId: _cachedUserId);
      primaryContact = primaryRes.data;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// Triggers the 5-second emergency countdown sequence.
  void triggerSos({String? rideId, double? rideDistanceKm, Duration? rideDuration}) {
    if (sosState == SosState.countdown || sosState == SosState.activeEmergency) return;

    sosState = SosState.countdown;
    countdownSeconds = 5;
    timeline.clear();
    timeline.logEvent('SOS Triggered', 'Manual trigger activated by rider', 'sos_icon');

    NotificationService.instance.notifyEmergency(
      title: 'RiderMate Emergency',
      body: 'SOS countdown initiated. Tap to open active emergency tracking.',
      rideId: rideId,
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
    bool viaWhatsApp = false,
  }) {
    _countdownTimer?.cancel();
    _activateEmergencyMode(
      rideId: rideId,
      rideDistanceKm: rideDistanceKm,
      rideDuration: rideDuration,
      viaWhatsApp: viaWhatsApp,
    );
  }

  /// Cancels the SOS sequence during countdown.
  void cancelSos() {
    _countdownTimer?.cancel();
    _locationTrackingTimer?.cancel();

    if (currentSosEvent != null && currentSosEvent!.status == SosStatus.countdown) {
      final cancelledEvent = currentSosEvent!.copyWith(
        status: SosStatus.cancelled,
        cancelledAt: DateTime.now(),
      );
      _repository.updateSosEvent(cancelledEvent);
    }

    sosState = SosState.cancelled;
    timeline.logEvent('SOS Cancelled', 'Rider cancelled false alarm', 'cancel_icon');
    setState(ViewState.initial);
    if (!_isDisposed) notifyListeners();
  }

  /// Activates full emergency mode upon countdown completion or instant trigger.
  Future<void> _activateEmergencyMode({
    String? rideId,
    double? rideDistanceKm,
    Duration? rideDuration,
    bool viaWhatsApp = false,
  }) async {
    sosState = SosState.activeEmergency;
    setState(ViewState.loading);
    timeline.logEvent('Emergency Activated', 'Obtaining location & dispatching alerts', 'alert_icon');

    NotificationService.instance.notifyEmergency(
      title: 'RiderMate Emergency Active',
      body: 'SOS activated. Live emergency tracking & contacts alert active.',
      rideId: rideId,
    );

    // 1. Obtain best available GPS location without inventing fake coordinates
    double? lat;
    double? lng;
    double? accuracy;
    DateTime? locTime;

    try {
      final locRes = await _locationService.getCurrentLocation();
      if (locRes.isSuccess && locRes.data != null) {
        final loc = locRes.data!;
        lat = loc.latitude;
        lng = loc.longitude;
        accuracy = loc.accuracy;
        locTime = DateTime.fromMillisecondsSinceEpoch(loc.timestamp);
        // Privacy: Do not log raw GPS in production timeline
        timeline.logEvent(
          'GPS Location Acquired',
          'GPS fix acquired with valid coordinates',
          'location_icon',
        );
      } else {
        timeline.logEvent(
          'GPS Location Unavailable',
          'Sensor did not return valid coordinates',
          'location_icon',
        );
      }
    } catch (_) {
      timeline.logEvent(
        'GPS Location Unavailable',
        'Could not obtain device location',
        'location_icon',
      );
    }

    // Load latest contacts
    await loadContacts();
    final targetContact = primaryContact ?? (contacts.isNotEmpty ? contacts.first : null);

    // 2. Create canonical SOS event with central builder
    final String eventId = 'sos_${DateTime.now().millisecondsSinceEpoch}';
    final emergencyMessage = EmergencyMessageBuilder.build(
      riderName: _cachedUserName,
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
    );

    final event = SosEventModel(
      id: eventId,
      userId: _cachedUserId,
      rideId: rideId,
      status: SosStatus.active,
      latitude: lat,
      longitude: lng,
      accuracy: accuracy,
      locationTimestamp: locTime ?? DateTime.now(),
      startedAt: DateTime.now(),
      contactAttempts: [],
      message: emergencyMessage,
    );

    currentSosEvent = event;

    // 3. Save locally in SQLite (offline-first)
    await _repository.saveSosEvent(event);

    // 4. Contact emergency contact
    List<String> attempts = [];
    if (targetContact != null) {
      final normalizedPhone = PhoneNumberUtils.normalize(targetContact.phoneNumber);
      if (viaWhatsApp) {
        final waRes = await _smsService.sendWhatsApp(normalizedPhone, event.message);
        final waStatus = waRes.isSuccess ? 'WhatsApp opened' : 'WhatsApp open failed';
        attempts.add('${targetContact.name}: $waStatus');
        timeline.logEvent('Emergency WhatsApp', 'Launched for ${targetContact.name}', 'sms_icon');
      } else {
        // Dispatch SMS Draft
        final smsRes = await _smsService.sendSms(normalizedPhone, event.message);
        final smsStatus = smsRes.isSuccess ? 'SMS composer opened' : 'SMS dispatch failed';
        attempts.add('${targetContact.name}: $smsStatus');
        timeline.logEvent('Emergency SMS', 'Launched for ${targetContact.name}', 'sms_icon');
      }

      // Next initiate native phone call
      final callRes = await _callService.placeCall(normalizedPhone);
      final callStatus = callRes.isSuccess ? 'Call initiated' : 'Call failed: ${callRes.error?.message}';
      attempts.add('${targetContact.name}: $callStatus');
      timeline.logEvent('Emergency Call', 'Initiated for ${targetContact.name}', 'phone_icon');
    } else {
      timeline.logEvent('No Emergency Contact', 'No contacts configured by rider', 'warning_icon');
      attempts.add('No contacts configured');
    }

    // 5. Update SOS event with contact attempts
    final updatedEvent = event.copyWith(contactAttempts: attempts);
    currentSosEvent = updatedEvent;
    await _repository.updateSosEvent(updatedEvent);

    // 6. Sync to cloud (Firebase)
    _syncService.syncSosEvent(updatedEvent);

    // 7. Start periodic 15s location updates during emergency
    _startLiveLocationTracking();

    setState(ViewState.success);
    if (!_isDisposed) notifyListeners();
  }

  /// Dispatches instant draft SMS to primary emergency contact with live location and details,
  /// then immediately initiates the phone call.
  Future<Result<String>> dispatchEmergencyDraftAndCall({bool viaWhatsApp = false}) async {
    await loadContacts();
    final targetContact = primaryContact ?? (contacts.isNotEmpty ? contacts.first : null);
    if (targetContact == null) {
      return Result.failure(
        const ValidationError('No emergency contact configured. Please add one.'),
      );
    }

    final normalized = PhoneNumberUtils.normalize(targetContact.phoneNumber);
    if (!PhoneNumberUtils.isValid(normalized)) {
      return Result.failure(
        const ValidationError('Invalid emergency phone number'),
      );
    }

    double? lat = currentSosEvent?.latitude;
    double? lng = currentSosEvent?.longitude;
    try {
      final locRes = await _locationService.getCurrentLocation();
      if (locRes.isSuccess && locRes.data != null) {
        lat = locRes.data!.latitude;
        lng = locRes.data!.longitude;
      }
    } catch (_) {}

    final msg = EmergencyMessageBuilder.build(
      riderName: _cachedUserName,
      latitude: lat,
      longitude: lng,
      timestamp: DateTime.now(),
    );

    if (viaWhatsApp) {
      final waRes = await _smsService.sendWhatsApp(normalized, msg);
      if (!waRes.isSuccess) {
        return Result.failure(waRes.error ?? const UnknownError('Failed to open WhatsApp'));
      }
    } else {
      final smsRes = await _smsService.sendSms(normalized, msg);
      if (!smsRes.isSuccess) {
        return Result.failure(smsRes.error ?? const UnknownError('Failed to open SMS composer'));
      }
    }

    final callRes = await _callService.placeCall(normalized);
    if (callRes.isSuccess) {
      return Result.success('Calling ${targetContact.name}');
    } else {
      return Result.failure(callRes.error ?? const UnknownError('Unable to start call'));
    }
  }

  /// One-click draft SMS dispatch for trusted contact.
  /// If no contact is configured, returns a failure without inventing fake numbers.
  Future<Result<String>> dispatchSmsOnly() async {
    isActionInProgress = true;
    notifyListeners();
    try {
      await loadContacts();
      final targetContact = primaryContact ?? (contacts.isNotEmpty ? contacts.first : null);
      if (targetContact == null) {
        return Result.failure(
          const ValidationError('No emergency contact configured. Please add one.'),
        );
      }

      final normalized = PhoneNumberUtils.normalize(targetContact.phoneNumber);
      if (!PhoneNumberUtils.isValid(normalized)) {
        return Result.failure(
          const ValidationError('Invalid emergency phone number'),
        );
      }

      double? lat = currentSosEvent?.latitude;
      double? lng = currentSosEvent?.longitude;
      try {
        final locRes = await _locationService.getCurrentLocation();
        if (locRes.isSuccess && locRes.data != null) {
          lat = locRes.data!.latitude;
          lng = locRes.data!.longitude;
        }
      } catch (_) {}

      final msg = EmergencyMessageBuilder.build(
        riderName: _cachedUserName,
        latitude: lat,
        longitude: lng,
        timestamp: DateTime.now(),
      );

      final res = await _smsService.sendSms(normalized, msg);
      if (res.isSuccess) {
        return Result.success('SMS composer opened');
      } else {
        return Result.failure(res.error ?? const UnknownError('Failed to open SMS composer'));
      }
    } finally {
      isActionInProgress = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// One-click WhatsApp dispatch for trusted contact.
  /// If WhatsApp is not installed, returns an error without crashing.
  Future<Result<String>> dispatchWhatsAppOnly() async {
    isActionInProgress = true;
    notifyListeners();
    try {
      await loadContacts();
      final targetContact = primaryContact ?? (contacts.isNotEmpty ? contacts.first : null);
      if (targetContact == null) {
        return Result.failure(
          const ValidationError('No emergency contact configured. Please add one.'),
        );
      }

      final normalized = PhoneNumberUtils.normalize(targetContact.phoneNumber);
      if (!PhoneNumberUtils.isValid(normalized)) {
        return Result.failure(
          const ValidationError('Invalid emergency phone number for WhatsApp'),
        );
      }

      double? lat = currentSosEvent?.latitude;
      double? lng = currentSosEvent?.longitude;
      try {
        final locRes = await _locationService.getCurrentLocation();
        if (locRes.isSuccess && locRes.data != null) {
          lat = locRes.data!.latitude;
          lng = locRes.data!.longitude;
        }
      } catch (_) {}

      final msg = EmergencyMessageBuilder.build(
        riderName: _cachedUserName,
        latitude: lat,
        longitude: lng,
        timestamp: DateTime.now(),
      );

      final res = await _smsService.sendWhatsApp(normalized, msg);
      if (res.isSuccess) {
        return Result.success('WhatsApp opened');
      } else {
        return Result.failure(res.error ?? const UnknownError('Failed to open WhatsApp'));
      }
    } finally {
      isActionInProgress = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// One-click direct phone call.
  /// Uses Android native CALL_PHONE intent when permission is granted.
  Future<Result<String>> dispatchCallOnly({String? overridePhone}) async {
    isActionInProgress = true;
    notifyListeners();
    try {
      await loadContacts();
      final targetContact = primaryContact ?? (contacts.isNotEmpty ? contacts.first : null);
      final rawPhone = overridePhone ?? targetContact?.phoneNumber;

      if (rawPhone == null || rawPhone.trim().isEmpty) {
        return Result.failure(
          const ValidationError('No emergency contact configured. Please add one.'),
        );
      }

      final normalized = PhoneNumberUtils.normalize(rawPhone);
      if (!PhoneNumberUtils.isValid(normalized)) {
        return Result.failure(
          const ValidationError('Invalid emergency phone number'),
        );
      }

      final res = await _callService.placeCall(normalized);
      if (res.isSuccess) {
        final displayName = targetContact != null && targetContact.phoneNumber == rawPhone
            ? targetContact.name
            : PhoneNumberUtils.formatDisplay(normalized);
        return Result.success('Calling $displayName');
      } else {
        return Result.failure(res.error ?? const UnknownError('Unable to start call'));
      }
    } finally {
      isActionInProgress = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  /// Starts live periodic GPS location tracking while emergency is active.
  void _startLiveLocationTracking() {
    _locationTrackingTimer?.cancel();
    _locationTrackingTimer = Timer.periodic(const Duration(seconds: 15), (_) async {
      if (sosState != SosState.activeEmergency || currentSosEvent == null || _isDisposed) {
        _locationTrackingTimer?.cancel();
        return;
      }

      try {
        final locRes = await _locationService.getCurrentLocation();
        if (locRes.isSuccess && locRes.data != null) {
          final loc = locRes.data!;
          final updated = currentSosEvent!.copyWith(
            latitude: loc.latitude,
            longitude: loc.longitude,
            accuracy: loc.accuracy,
            locationTimestamp: DateTime.fromMillisecondsSinceEpoch(loc.timestamp),
          );
          currentSosEvent = updated;
          await _repository.updateSosEvent(updated);
          _syncService.syncSosEvent(updated);
          timeline.logEvent(
            'Location Updated',
            'GPS coordinates refreshed',
            'refresh_icon',
          );
          if (!_isDisposed) notifyListeners();
        }
      } catch (_) {}
    });
  }

  /// Resolves the emergency ("I'm Safe").
  Future<void> resolveEmergency() async {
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
    super.dispose();
  }
}
