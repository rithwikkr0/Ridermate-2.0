import 'package:flutter_test/flutter_test.dart';
import 'package:ridermate/core/services/storage_service.dart';
import 'package:ridermate/features/safety/controllers/arrival_check_in.dart';
import 'package:ridermate/features/safety/controllers/handlebar_button.dart';

void main() {
  test(
    'a saved offline check-in restores after restart and can be extended and completed',
    () async {
      final storage = MockStorageService();
      final first = ArrivalCheckInController(storage);
      final eta = DateTime.now().add(const Duration(hours: 1));
      await first.load('rider');
      await first.schedule('contact', eta);
      await first.schedule('other', eta);
      first.dispose();

      final restored = ArrivalCheckInController(storage);
      addTearDown(restored.dispose);
      await restored.load('rider');
      expect(restored.current!.contactId, 'contact');
      await restored.extend(const Duration(minutes: 15));
      expect(restored.current!.eta, eta.toUtc().add(const Duration(minutes: 15)));
      await restored.finish(ArrivalStatus.arrived);
      await restored.finish(ArrivalStatus.cancelled);
      expect(restored.current!.status, ArrivalStatus.arrived);

      await restored.schedule('contact', eta);
      await restored.finish(ArrivalStatus.cancelled);
      expect(restored.current!.status, ArrivalStatus.cancelled);
      await restored.load('other-rider');
      expect(restored.current, isNull);
    },
  );

  test('overdue transition occurs at the deadline and is idempotent', () {
    final eta = DateTime.utc(2026, 12, 15);
    final item = ArrivalCheckIn('contact', eta, ArrivalStatus.scheduled);
    expect(item.at(eta.subtract(const Duration(seconds: 1))), same(item));
    final overdue = item.at(eta);
    expect(overdue.status, ArrivalStatus.overdue);
    expect(overdue.at(eta.add(ArrivalCheckIn.gracePeriod)), same(overdue));
  });

  test(
    'BLE event separates real presses and tests and rejects malformed data',
    () {
      const id = [1, 2, 3, 4, 5, 6, 7, 8];
      final press = BleButtonEvent.decode([0x53, ...id])!;
      final testReply = BleButtonEvent.decode([0x54, ...id])!;
      expect(press.test, false);
      expect(testReply.test, true);
      expect(press.id, testReply.id);
      final events = BleButtonDeduplicator();
      expect(events.accept(press), true);
      expect(events.accept(press), false);
      expect(BleButtonEvent.decode([0x41, ...id]), isNull);
      expect(BleButtonEvent.decode([0x53]), isNull);
    },
  );
}
