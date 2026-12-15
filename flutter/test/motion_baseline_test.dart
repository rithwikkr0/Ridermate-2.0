import 'package:flutter_test/flutter_test.dart';
import 'package:ridermate/features/safety/models/safety_models.dart';
import 'package:ridermate/features/safety/services/crash_detection_engine.dart';

void main() {
  test('the threshold baseline has measurable errors on a synthetic fixture', () {
    const ordinaryJolts = [0.6, 2.0, 4.2, 6.0];
    const checkInEvents = [3.9, 4.1, 6.9, 7.1];
    final flag = DeviceCrashDetectionEngine.classifyPeak;

    expect(ordinaryJolts.where((g) => flag(g) != null).length, 2);
    expect(checkInEvents.where((g) => flag(g) == null).length, 1);
    expect(flag(7), CrashSeverity.majorCrash);
    expect(flag(double.nan), isNull);
  });
}
