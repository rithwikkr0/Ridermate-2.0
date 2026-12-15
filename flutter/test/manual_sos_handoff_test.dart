import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ridermate/core/errors/app_error.dart';
import 'package:ridermate/core/errors/result.dart';
import 'package:ridermate/core/models/ride_point_model.dart';
import 'package:ridermate/core/services/location_service.dart';
import 'package:ridermate/features/safety/controllers/sos_controller.dart';
import 'package:ridermate/features/safety/models/emergency_contact_model.dart';
import 'package:ridermate/features/safety/models/sos_event_model.dart';
import 'package:ridermate/features/safety/repositories/emergency_repository.dart';
import 'package:ridermate/features/safety/services/emergency_call_service.dart';
import 'package:ridermate/features/safety/services/emergency_sms_service.dart';

class TestRepository extends Fake implements EmergencyRepository {
  TestRepository(this.contact);
  final EmergencyContact? contact;
  int saved = 0;

  @override
  Future<Result<List<EmergencyContact>>> getContacts({
    required String userId,
  }) async => Result.success([if (contact != null) contact!]);

  @override
  Future<Result<EmergencyContact?>> getPrimaryContact({
    required String userId,
  }) async => Result.success(contact);

  @override
  Future<Result<SosEventModel>> saveSosEvent(SosEventModel event) async {
    saved++;
    return Result.success(event);
  }

  @override
  Future<Result<SosEventModel>> updateSosEvent(SosEventModel event) async =>
      Result.success(event);
}

class MissingLocation extends DeviceLocationService {
  @override
  Future<Result<RidePointModel>> getCurrentLocation() async =>
      Result.failure(const PermissionError('Denied'));

  @override
  Future<RidePointModel?> getRecentLastKnownLocation(
    Duration maximumAge,
  ) async => null;
}

class TestSms extends EmergencySmsService {
  int launches = 0;
  @override
  Future<Result<bool>> sendSms(String phoneNumber, String message) async {
    launches++;
    return Result.success(false);
  }
}

class TestCall extends EmergencyCallService {
  int launches = 0;
  @override
  Future<Result<bool>> placeCall(String phoneNumber) async {
    launches++;
    return Result.success(true);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'cached SMS includes a snapshot pin and its actual capture timestamp',
    () {
      final message = const EmergencySmsService().buildEmergencyMessage(
        riderName: 'Test',
        latitude: 10,
        longitude: 12,
        timestamp: DateTime.utc(2026, 12, 15, 10, 05),
        locationTimestamp: DateTime.utc(2026, 12, 15, 10),
        lastKnown: true,
      );
      expect(message, contains('Last-known location pin'));
      expect(message, contains('q=10.000000,12.000000'));
      expect(message, contains('2026-12-15T10:00:00.000Z'));
      expect(message, isNot(contains('Live Location')));
    },
  );

  for (final hasContact in [true, false]) {
    test(
      'SOS drafts are explicit and report launch result (contact: $hasContact)',
      () async {
        final now = DateTime.now();
        final repository = TestRepository(
          hasContact
              ? EmergencyContact(
                  id: 'contact',
                  userId: 'user_guest',
                  name: 'Test contact',
                  phoneNumber: '+12025550123',
                  relationship: 'Test',
                  isPrimary: true,
                  createdAt: now,
                  updatedAt: now,
                )
              : null,
        );
        final sms = TestSms();
        final call = TestCall();
        final controller = SosController(
          repository: repository,
          smsService: sms,
          callService: call,
          locationService: MissingLocation(),
        );
        addTearDown(controller.dispose);
        controller.triggerImmediateSos();
        controller.triggerImmediateSos();
        await Future<void>.delayed(Duration.zero);

        expect(repository.saved, 1);
        expect(
          controller.currentSosEvent!.message,
          contains('Location unavailable'),
        );
        expect(sms.launches, 0);
        expect(call.launches, 0);
        final result = await controller.dispatchSmsOnly();
        expect(
          result,
          contains(hasContact ? 'Could not open' : 'Add a trusted contact'),
        );
        expect(sms.launches, hasContact ? 1 : 0);
        expect(call.launches, 0);
        expect(
          controller.currentSosEvent!.contactAttempts.single,
          contains(result),
        );
      },
    );
  }
}
