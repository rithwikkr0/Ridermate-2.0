import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../../../core/services/storage_service.dart';

class BleButtonEvent {
  const BleButtonEvent(this.kind, this.id);
  final int kind;
  final String id;

  static BleButtonEvent? decode(List<int> bytes) {
    if (bytes.length != 9 || (bytes.first != 0x53 && bytes.first != 0x54)) {
      return null;
    }
    return BleButtonEvent(bytes.first, bytes.skip(1).join('.'));
  }

  bool get test => kind == 0x54;
}

class BleButtonDeduplicator {
  final Set<String> _seen = {};

  bool accept(BleButtonEvent event) {
    if (!_seen.add(event.id)) return false;
    if (_seen.length > 128) _seen.remove(_seen.first);
    return true;
  }

  void clear() => _seen.clear();
}

class HandlebarButton extends ChangeNotifier {
  HandlebarButton(this._storage, this._onSos);

  static final serviceId = Guid('90f1a000-4ec0-44eb-8a9a-48d369b8aa00');
  static final eventId = Guid('90f1a001-4ec0-44eb-8a9a-48d369b8aa00');
  static final controlId = Guid('90f1a002-4ec0-44eb-8a9a-48d369b8aa00');
  static const _storageKey = 'ridermate_handlebar_button';

  final StorageService _storage;
  final VoidCallback _onSos;
  final _deduplicator = BleButtonDeduplicator();
  BluetoothDevice? _device;
  BluetoothCharacteristic? _control;
  StreamSubscription<BluetoothConnectionState>? _connection;
  StreamSubscription<List<int>>? _events;
  String? pairedId;
  String? result;
  bool busy = false;
  bool _disposed = false;

  bool get connected => _device?.isConnected == true && _control != null;

  Future<void> load() async {
    pairedId = await _storage.getString(_storageKey);
    _changed();
  }

  Future<void> scan() => _run(() async {
    if (pairedId != null) {
      result = 'Forget the saved button before pairing another one.';
      return;
    }
    await FlutterBluePlus.startScan(
      withServices: [serviceId],
      timeout: const Duration(seconds: 8),
    );
    result = 'Choose your handlebar button from the results.';
  });

  Future<void> reconnect() async {
    final id = pairedId;
    if (id != null) await pair(BluetoothDevice.fromId(id));
  }

  Future<void> pair(BluetoothDevice device) => _run(() async {
    final id = device.remoteId.str;
    if (pairedId != null && pairedId != id) {
      result = 'Forget the current button before pairing another one.';
      return;
    }
    await FlutterBluePlus.stopScan();
    await _disconnect();
    _device = device;
    try {
      await device.connect(timeout: const Duration(seconds: 10));
      await device.createBond(timeout: 15);
      final services = await device.discoverServices();
      final service = services.firstWhere((s) => s.uuid == serviceId);
      final events = service.characteristics.firstWhere(
        (c) => c.uuid == eventId,
      );
      final control = service.characteristics.firstWhere(
        (c) => c.uuid == controlId,
      );
      await _storage.setString(_storageKey, id);
      pairedId = id;
      _control = control;
      _events = events.onValueReceived.listen((value) {
        unawaited(_receive(device, value));
      });
      _connection = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected &&
            identical(_device, device)) {
          _control = null;
          result = 'Button disconnected. Reconnect to use it again.';
          _changed();
        }
      });
      await events.setNotifyValue(true);
      result = 'Button connected.';
    } catch (_) {
      await _disconnect();
      rethrow;
    }
  });

  Future<void> forget() => _run(() async {
    await _disconnect();
    await _storage.remove(_storageKey);
    pairedId = null;
    _deduplicator.clear();
    result =
        'Button forgotten. Remove the Android Bluetooth bond separately if needed.';
  });

  Future<void> test() => _run(() async {
    if (!connected) {
      result = 'Connect the button first.';
      return;
    }
    result = 'Waiting for a test reply.';
    await _control!.write([0x54], withoutResponse: false);
  });

  Future<void> _receive(BluetoothDevice device, List<int> payload) async {
    final control = _control;
    final event = BleButtonEvent.decode(payload);
    if (_disposed ||
        !identical(device, _device) ||
        device.remoteId.str != pairedId ||
        event == null ||
        control == null ||
        !connected) {
      return;
    }
    if (_deduplicator.accept(event)) {
      if (!event.test) _onSos();
      result = event.test
          ? 'Test reply received. No SOS triggered.'
          : 'Button press received by phone.';
      _changed();
    }
    try {
      await control.write([0x41, ...payload.skip(1)], withoutResponse: false);
    } catch (_) {
      // The accessory can retry the same event without triggering SOS twice.
    }
  }

  Future<void> _disconnect() async {
    final device = _device;
    _device = null;
    _control = null;
    await _events?.cancel();
    await _connection?.cancel();
    if (device != null && device.isConnected) await device.disconnect();
  }

  Future<void> _run(Future<void> Function() operation) async {
    if (busy || _disposed) return;
    busy = true;
    _changed();
    try {
      await operation();
    } catch (_) {
      result =
          'Bluetooth action failed. Check Bluetooth, permissions and the button.';
    } finally {
      busy = false;
      _changed();
    }
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_disconnect().catchError((Object _) {}));
    super.dispose();
  }
}
