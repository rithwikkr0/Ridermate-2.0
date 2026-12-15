import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/notifications/models/notification_type.dart';
import '../../../core/notifications/services/notification_service.dart';
import '../../../core/services/storage_service.dart';

enum ArrivalStatus {
  scheduled,
  arrived,
  cancelled,
  overdue,
  escalationAttempted,
}

class ArrivalCheckIn {
  const ArrivalCheckIn(this.contactId, this.eta, this.status);

  static const gracePeriod = Duration(minutes: 5);

  final String contactId;
  final DateTime eta;
  final ArrivalStatus status;

  bool get active =>
      status == ArrivalStatus.scheduled ||
      status == ArrivalStatus.overdue ||
      status == ArrivalStatus.escalationAttempted;

  ArrivalCheckIn at(DateTime now) =>
      status == ArrivalStatus.scheduled && !now.isBefore(eta)
      ? withStatus(ArrivalStatus.overdue)
      : this;

  bool canShareMissedCheckIn(DateTime now) =>
      (status == ArrivalStatus.overdue ||
          status == ArrivalStatus.escalationAttempted) &&
      !now.isBefore(eta.add(gracePeriod));

  ArrivalCheckIn withStatus(ArrivalStatus value) =>
      ArrivalCheckIn(contactId, eta, value);

  Map<String, dynamic> toJson() => {
    'contactId': contactId,
    'eta': eta.toUtc().toIso8601String(),
    'status': status.name,
  };

  factory ArrivalCheckIn.fromJson(Map<String, dynamic> json) => ArrivalCheckIn(
    json['contactId'] as String,
    DateTime.parse(json['eta'] as String),
    ArrivalStatus.values.byName(json['status'] as String),
  );
}

class ArrivalCheckInController extends ChangeNotifier {
  ArrivalCheckInController(this._storage);

  final StorageService _storage;
  Timer? _timer;
  ArrivalCheckIn? current;
  String? _userId;
  bool _disposed = false;
  Future<void> _pending = Future<void>.value();

  Future<void> _queue(Future<void> Function() action) {
    final operation = _pending.then((_) async {
      if (!_disposed) await action();
    });
    _pending = operation.catchError((Object error, StackTrace stack) {
      debugPrint('Unable to save arrival check-in: ${error.runtimeType}');
    });
    return operation;
  }

  String get _key => 'arrival_check_in_${_userId ?? 'user_guest'}';

  Future<void> load(String userId) => _queue(() async {
    if (_userId == userId) return;
    _timer?.cancel();
    _userId = userId;
    current = null;
    final json = await _storage.getString(_key);
    if (json != null) {
      try {
        current = ArrivalCheckIn.fromJson(
          jsonDecode(json) as Map<String, dynamic>,
        );
      } on FormatException {
        // An unreadable record does not prevent a fresh check-in.
      } on ArgumentError {
        // An unknown saved state does not prevent a fresh check-in.
      } on TypeError {
        // Older or malformed records can be replaced.
      }
    }
    await _advance();
    if (!_disposed) notifyListeners();
  });

  Future<void> schedule(String contactId, DateTime eta) => _queue(() async {
    if (_userId == null) throw StateError('Check-in account is still loading');
    if (current?.active == true || !eta.isAfter(DateTime.now())) return;
    await _save(ArrivalCheckIn(contactId, eta, ArrivalStatus.scheduled));
  });

  Future<void> extend(Duration by) => _queue(() async {
    final item = current;
    if (item == null || !item.active || by <= Duration.zero) return;
    final now = DateTime.now();
    final base = item.eta.isAfter(now) ? item.eta : now;
    await _save(
      ArrivalCheckIn(item.contactId, base.add(by), ArrivalStatus.scheduled),
    );
  });

  Future<void> finish(ArrivalStatus status) => _queue(() async {
    final item = current;
    if (item == null || !item.active) return;
    if (status != ArrivalStatus.arrived && status != ArrivalStatus.cancelled) {
      throw ArgumentError.value(status);
    }
    await _save(item.withStatus(status));
  });

  Future<bool?> openMissedDraft(Future<bool> Function(String) open) async {
    bool? opened;
    await _queue(() async {
      final item = current;
      if (item == null || !item.canShareMissedCheckIn(DateTime.now())) return;
      opened = await open(item.contactId);
      await _save(item.withStatus(ArrivalStatus.escalationAttempted));
    });
    return opened;
  }

  Future<void> _advance() async {
    final item = current;
    if (item == null) return;
    final advanced = item.at(DateTime.now());
    if (identical(item, advanced)) {
      _arm();
      return;
    }
    await _save(advanced);
    if (_disposed) return;
    unawaited(
      NotificationService.instance.notify(
        title: 'Arrival check-in due',
        body: 'Confirm you arrived, extend the time, or cancel the check-in.',
        type: NotificationType.safety,
        route: '/safety/arrival',
        entityId: 'arrival-${item.eta.millisecondsSinceEpoch}',
        userId: _userId,
      ),
    );
  }

  Future<void> _save(ArrivalCheckIn item) async {
    await _storage.setString(_key, jsonEncode(item.toJson()));
    if (_disposed) return;
    current = item;
    _arm();
    notifyListeners();
  }

  void _arm() {
    _timer?.cancel();
    final item = current;
    if (_disposed || item == null) return;
    if (item.status == ArrivalStatus.overdue) {
      final remaining = item.eta
          .add(ArrivalCheckIn.gracePeriod)
          .difference(DateTime.now());
      if (remaining > Duration.zero) {
        _timer = Timer(remaining, () {
          if (!_disposed) notifyListeners();
        });
      }
      return;
    }
    if (item.status != ArrivalStatus.scheduled) return;
    _timer = Timer(item.eta.difference(DateTime.now()), () {
      unawaited(_queue(_advance).catchError((Object _) {}));
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
