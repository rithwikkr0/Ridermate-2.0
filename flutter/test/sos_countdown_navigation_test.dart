import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:ridermate/core/errors/result.dart';
import 'package:ridermate/core/services/location_service.dart';
import 'package:ridermate/features/rides/controllers/ride_controller.dart';
import 'package:ridermate/features/rides/repositories/ride_repository.dart';
import 'package:ridermate/features/safety/controllers/sos_controller.dart';
import 'package:ridermate/features/safety/models/emergency_contact_model.dart';
import 'package:ridermate/features/safety/models/sos_event_model.dart';
import 'package:ridermate/features/safety/repositories/emergency_repository.dart';
import 'package:ridermate/features/sos/screens/sos_countdown_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecordingEmergencyRepository implements EmergencyRepository {
  final events = <SosEventModel>[];

  @override
  Future<Result<List<EmergencyContact>>> getContacts({
    required String userId,
  }) async => Result.success([]);

  @override
  Future<Result<EmergencyContact?>> getPrimaryContact({
    required String userId,
  }) async => Result.success(null);

  @override
  Future<Result<SosEventModel>> saveSosEvent(SosEventModel event) async {
    events.add(event);
    return Result.success(event);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('Backing out cancels countdown and records no contact attempts', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final repository = RecordingEmergencyRepository();
    final sos = SosController(repository: repository);
    final rides = RideController(MockRideRepository(), MockLocationService());
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/countdown'),
              child: const Text('Open countdown'),
            ),
          ),
        ),
        GoRoute(
          path: '/countdown',
          builder: (_, _) => const SosCountdownScreen(),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: sos),
          ChangeNotifierProvider.value(value: rides),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('Open countdown'));
    await tester.pumpAndSettle();
    expect(sos.sosState, SosState.countdown);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 6));

    expect(find.text('Open countdown'), findsOneWidget);
    expect(sos.sosState, SosState.cancelled);
    expect(repository.events.single.status, SosStatus.cancelled);
    expect(repository.events.single.contactAttempts, isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
    rides.dispose();
    sos.dispose();
  });
}
