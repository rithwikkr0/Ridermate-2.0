import 'package:flutter/material.dart';
import 'package:ridermate/features/garage/models/challan_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:ridermate/features/garage/controllers/garage_controller.dart';
import 'package:ridermate/features/garage/models/garage_models.dart';
import 'package:ridermate/features/garage/screens/garage_dashboard_screen.dart';

class _Garage extends ChangeNotifier implements GarageController {
  List<MaintenanceRecord> _history = [];
  @override
  List<MaintenanceRecord> get serviceHistory => _history;
  @override
  List<ChallanModel> get challans => [];
  final saved = <VehicleModel>[];
  @override
  VehicleModel? get primaryVehicle => null;
  @override
  List<VehicleModel> get vehicles => [];
  @override
  Future<void> saveVehicle(VehicleModel vehicle) async {
    saved.add(vehicle);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'RM-36 invalid vehicle shows actionable errors above form and keeps corrections',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final garage = _Garage();
      await tester.pumpWidget(
        ChangeNotifierProvider<GarageController>.value(
          value: garage,
          child: const MaterialApp(home: GarageDashboardScreen()),
        ),
      );
      Future<void> press(String text) async {
        final f = find.text(text).first;
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await press('Add vehicle');
      await press('Royal Enfield');
      await press('Save vehicle');
      expect(find.text('Check vehicle details'), findsOneWidget);
      expect(find.textContaining('model year'), findsOneWidget);
      expect(find.textContaining('odometer reading'), findsOneWidget);
      expect(garage.saved, isEmpty);
      await press('Edit');
      expect(find.text('Classic 350'), findsOneWidget);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(3), '2024');
      await tester.enterText(fields.at(4), '-1');
      await press('Save vehicle');
      expect(find.textContaining('model year'), findsNothing);
      expect(find.textContaining('odometer reading'), findsOneWidget);
      expect(garage.saved, isEmpty);
      await press('Edit');
      await tester.enterText(fields.at(4), '0');
      await press('Save vehicle');
      expect(garage.saved.single.year, 2024);
      expect(garage.saved.single.odometerKm, 0);
      expect(find.text('Save vehicle'), findsNothing);
    },
  );

  testWidgets(
    'Service history omits trailing separator when workshop is blank',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final garage = _Garage()
        .._history = [
          MaintenanceRecord(
            id: 'm1',
            userId: 'u1',
            vehicleId: 'v1',
            serviceType: 'Chain Lube',
            date: DateTime(2026, 12, 20),
            odometer: 1280,
            cost: 450,
            notes: '',
            workshopName: '   ',
            createdAt: DateTime(2026, 12, 20),
          ),
        ];
      await tester.pumpWidget(
        ChangeNotifierProvider<GarageController>.value(
          value: garage,
          child: const MaterialApp(home: GarageDashboardScreen()),
        ),
      );
      await tester.tap(find.text('Service'));
      await tester.pumpAndSettle();
      expect(find.text('Odo: 1280 km'), findsOneWidget);
      expect(find.textContaining('•'), findsNothing);
    },
  );
}
