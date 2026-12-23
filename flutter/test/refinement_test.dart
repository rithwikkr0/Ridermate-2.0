import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ridermate/core/widgets/rm_bottom_nav.dart';
import 'package:ridermate/features/home/screens/dashboard_screen.dart';
import 'package:ridermate/features/profile/controllers/profile_controller.dart';
import 'package:ridermate/features/profile/repositories/user_repository.dart';
import 'package:ridermate/features/safety/controllers/sos_controller.dart';
import 'package:ridermate/features/rides/controllers/ride_controller.dart';
import 'package:ridermate/features/rides/screens/success_ride_saved_screen.dart';
import 'package:ridermate/features/rides/models/ride_engine_model.dart';
import 'package:ridermate/features/rides/repositories/ride_repository.dart';
import 'package:ridermate/core/services/location_service.dart';
import 'package:ridermate/features/safety/controllers/handlebar_button.dart';
import 'manual_sos_handoff_test.dart';

RideEngineModel ride(int i, {String owner = 'qa'}) => RideEngineModel(
  id: 'r$i',
  userId: owner,
  title: 'Trip $i',
  vehicle: 'QA',
  startTime: DateTime.utc(2026, 12, i),
  endTime: DateTime.utc(2026, 12, i, 1),
  duration: const Duration(seconds: 29),
  distanceKm: .137,
  averageSpeedKmh: i.toDouble(),
  maxSpeedKmh: 15,
  elevationMeters: 0,
  caloriesBurned: 0,
  weather: '',
  routePoints: [],
  rideScore: 0,
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'RM-009 compares only five earlier completed rides for same account',
    () {
      final history = [for (int i = 1; i <= 5; i++) ride(i)];
      expect(
        rideComparison(ride(6), [
          ...history.take(4),
          ride(7),
          ride(4, owner: 'other'),
        ]),
        contains('needed'),
      );
      expect(rideComparison(ride(6), history), contains('3.0 km/h'));
    },
  );
  test('Ride controller account switching isolates stored trips', () async {
    final repo = MockRideRepository();
    await repo.save(ride(1));
    await repo.save(ride(2, owner: 'other'));
    final c = RideController(repo, MockLocationService());
    c.setUserId('qa');
    await c.loadHistory();
    expect(c.rides.single.id, 'r1');
    c.selectRide(c.rides.single);
    c.setUserId('other');
    await c.loadHistory();
    expect(c.selectedRide, isNull);
    expect(c.rides.single.id, 'r2');
    c.dispose();
  });
  testWidgets('RM-008 actual duration and distance without sync claim', (
    tester,
  ) async {
    final c = RideController(MockRideRepository(), MockLocationService());
    c.selectRide(ride(1));
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: c,
        child: const MaterialApp(home: SuccessRideSavedScreen()),
      ),
    );
    expect(find.text('Saved locally'), findsOneWidget);
    expect(find.textContaining('137 m'), findsOneWidget);
    expect(find.textContaining('29s'), findsOneWidget);
    expect(find.textContaining('synced successfully'), findsNothing);
    c.dispose();
  });
  test('Mock BLE retry after lost acknowledgement only triggers once', () {
    final seen = BleButtonDeduplicator();
    final packets = <List<int>>[];
    int triggers = 0;
    void receive(List<int> bytes, {required bool connected}) {
      final event = BleButtonEvent.decode(bytes);
      if (!connected || event == null) return;
      if (seen.accept(event) && !event.test) triggers++;
      packets.add([0x41, ...bytes.skip(1)]);
    }

    final bytes = [0x53, 1, 2, 3, 4, 5, 6, 7, 8];
    receive(bytes, connected: false);
    receive([0x53], connected: true);
    expect(packets, isEmpty);
    for (var i = 0; i < 100; i++) {
      receive(bytes, connected: true);
    }
    expect(triggers, 1);
    expect(packets.length, 100);
    expect(packets.first, [0x41, 1, 2, 3, 4, 5, 6, 7, 8]);
  });
  for (final size in [
    const Size(320, 568),
    const Size(320, 640),
    const Size(360, 640),
    const Size(360, 800),
    const Size(390, 844),
    const Size(412, 915),
    const Size(432, 960),
    const Size(600, 960),
    const Size(800, 1280),
  ]) {
    for (final zoom in [1.0, 1.25, 1.5, 2.0]) {
      for (final light in [false, true]) {
        testWidgets(
          'Home + navigation ${size.width}x${size.height} scale $zoom light $light',
          (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);
            var selected = -1;
            await tester.pumpWidget(
              MultiProvider(
                providers: [
                  ChangeNotifierProvider(
                    create: (_) => ProfileController(MockUserRepository()),
                  ),
                  ChangeNotifierProvider(
                    create: (_) => SosController(
                      repository: TestRepository(null),
                      locationService: MissingLocation(),
                    ),
                  ),
                ],
                child: MaterialApp(
                  theme: light ? ThemeData.light() : ThemeData.dark(),
                  home: MediaQuery(
                    data: MediaQueryData(
                      size: size,
                      textScaler: TextScaler.linear(zoom),
                      padding: const EdgeInsets.only(top: 26, bottom: 24),
                    ),
                    child: Scaffold(
                      body: const DashboardScreen(
                        shellReservesNavigation: true,
                      ),
                      bottomNavigationBar: RiderNavigation(
                        index: 0,
                        select: (i) => selected = i,
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            expect(tester.takeException(), isNull);
            expect(find.byType(DashboardSos), findsOneWidget);
            final button = tester.getRect(find.byType(DashboardSos));
            expect(button.height, greaterThanOrEqualTo(48));
            expect(
              button.bottom,
              lessThanOrEqualTo(
                tester.getRect(find.byType(RiderNavigation)).top,
              ),
            );
            expect(find.text('Community'), findsNothing);
            for (final tab in [
              ('Garage', 6),
              ('Profile', 4),
              ('Ride', 5),
              ('Home', 0),
            ]) {
              await tester.tap(find.text(tab.$1));
              await tester.pump();
              expect(selected, tab.$2);
            }
            await tester.drag(
              find.byType(ListView).first,
              const Offset(0, -360),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
}
