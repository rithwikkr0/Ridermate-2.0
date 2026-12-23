import 'package:ridermate/features/profile/controllers/profile_controller.dart';
import 'package:ridermate/features/profile/repositories/user_repository.dart';
import 'package:ridermate/core/widgets/rm_scroll_body.dart';
import 'package:ridermate/features/safety/models/sos_event_model.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ridermate/features/home/screens/dashboard_screen.dart';
import 'package:ridermate/features/safety/controllers/sos_controller.dart';
import 'package:ridermate/features/safety/models/emergency_contact_model.dart';
import 'package:ridermate/features/safety/services/sos_dispatch.dart';
import 'package:ridermate/core/errors/result.dart';
import 'package:ridermate/core/models/ride_point_model.dart';
import 'manual_sos_handoff_test.dart';

class FakeChannels extends SosTransport {
  final calls = <String>[];
  final args = <Map<String, dynamic>>[];
  bool sms = true, phone = true, network = true, cell = true, airplane = false;
  String wa = 'Submitted';
  bool timeout = false, fail = false;
  @override
  Future<String> send(String channel, Map<String, dynamic> request) async {
    calls.add(channel);
    args.add(request);
    if (channel == 'whatsapp') {
      if (timeout) return Completer<String>().future;
      return network ? wa : 'Unavailable';
    }
    if (!cell || airplane) return 'Unavailable';
    if (channel == 'sms' && fail) return 'Failed';
    if (channel == 'sms') return sms ? 'Submitted' : 'Unavailable';
    return phone ? 'Initiated' : 'Unavailable';
  }
}

class Fix extends MissingLocation {
  Fix(this.age, {this.cached = false});
  final int age;
  final bool cached;
  RidePointModel get point => RidePointModel(
    latitude: 12,
    longitude: 70,
    timestamp: DateTime.now().millisecondsSinceEpoch - age,
    speed: 0,
  );
  @override
  Future<Result<RidePointModel>> getCurrentLocation() async =>
      cached ? super.getCurrentLocation() : Result.success(point);
  @override
  Future<RidePointModel?> getRecentLastKnownLocation(
    Duration maximumAge,
  ) async => cached ? point : null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final now = DateTime.now();
  final primary = EmergencyContact(
    id: 'a',
    userId: 'user_guest',
    name: 'Demo',
    phoneNumber: '+12025550101',
    isPrimary: true,
    createdAt: now,
    updatedAt: now,
  );
  final second = primary.copyWith(
    id: 'b',
    phoneNumber: '+12025550102',
    isPrimary: false,
  );
  late FakeChannels fake;
  late SosController c;
  late TestRepository repo;
  Future<void> start({MissingLocation? gps}) async {
    fake = FakeChannels();
    repo = TestRepository(primary);
    c = SosController(
      transport: fake,
      repository: repo,
      locationService: gps ?? MissingLocation(),
    );
    addTearDown(c.dispose);
    await Future<void>.delayed(Duration.zero);
    c.options = {'sms': true, 'call': true, 'whatsapp': true, 'test': false};
  }

  Future<void> fire() async {
    c.triggerImmediateSos();
    await Future<void>.delayed(Duration.zero);
  }

  String getLog() => c.currentSosEvent!.contactAttempts.join('\n');
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('001 006 single event per tap burst', () async {
    await start();
    c.triggerSos();
    final id = c.currentSosEvent!.id;
    c.triggerSos();
    expect(c.currentSosEvent!.id, id);
    expect(c.countdownSeconds, 5);
    c.cancelSos();
  });
  for (final cancel in [true, false]) {
    testWidgets(
      cancel ? '003 033 cancel blocks timer' : '002 countdown completes',
      (tester) async {
        fake = FakeChannels();
        repo = TestRepository(primary);
        c = SosController(
          transport: fake,
          repository: repo,
          locationService: MissingLocation(),
        );
        await tester.pump();
        c.contacts = [primary];
        c.options = {'sms': true, 'test': false};
        c.triggerSos();
        await tester.pump(const Duration(seconds: 4));
        expect(fake.calls, isEmpty);
        if (cancel) c.cancelSos();
        await tester.pump(const Duration(seconds: 2));
        expect(fake.calls, cancel ? [] : ['sms']);
        c.dispose();
      },
    );
  }
  test('005 031 instant sequence once', () async {
    await start();
    await c.setCountdownSeconds(0);
    c.triggerSos();
    c.triggerSos();
    await Future<void>.delayed(Duration.zero);
    expect(fake.calls, ['sms', 'whatsapp', 'call']);
  });
  test('007 primary plus deduplicated extras and immutable snapshot', () async {
    await start();
    c.contacts = [second, primary, second];
    c.triggerSos();
    c.contacts = [];
    await fire();
    expect(fake.args.map((a) => a['phone']), [
      primary.phoneNumber,
      second.phoneNumber,
      primary.phoneNumber,
      primary.phoneNumber,
    ]);
  });
  test('008 009 missing invalid and emergency short codes', () async {
    await start();
    c.contacts = [primary.copyWith(phoneNumber: '112')];
    await fire();
    expect(fake.calls, isEmpty);
    expect(c.outcome, contains('No contact reached'));
    expect(personalNumber('0 98765-43210'), '+919876543210');
    expect(personalNumber('0091 9876543210'), '+919876543210');
    expect(personalNumber('911'), isNull);
    expect(personalNumber('123+45678'), isNull);
  });
  for (final age in [0, 60000, 400000]) {
    test('010 012 013 GPS age $age', () async {
      await start(gps: Fix(age, cached: age > 0));
      await fire();
      final message = c.currentSosEvent!.message;
      expect(message.contains('Location updated:'), age < 300000);
      expect(message.contains('q=12.000000,70.000000'), age < 300000);
    });
  }
  test(
    '011 014 018 022 034 035 036 accurate content and channel labels',
    () async {
      await start();
      await fire();
      final event = c.currentSosEvent!;
      expect(event.message, startsWith('EMERGENCY SOS - RiderMate'));
      expect(event.message, contains('Location unavailable'));
      expect(
        event.message,
        contains(event.startedAt.toUtc().toIso8601String()),
      );
      expect(event.message, endsWith('Please contact the rider immediately.'));
      expect(
        event.message,
        isNot(
          matches(
            RegExp('invite|accident|live tracking|http', caseSensitive: false),
          ),
        ),
      );
      expect(getLog(), contains('SMS 1: Submitted'));
      expect(getLog(), contains('WhatsApp: Submitted'));
      expect(getLog(), contains('Call: Initiated'));
      expect(getLog(), isNot(contains('Delivered')));
    },
  );
  for (final mode in [
    '017 sms',
    '019 config',
    '021 consent',
    '023 call',
    '024 cell',
    '025 network',
    '026 airplane',
    '040 provider',
  ]) {
    test(mode, () async {
      await start();
      if (mode.endsWith('sms')) fake.sms = false;
      if (mode.endsWith('config') || mode.endsWith('consent')) {
        fake.wa = 'Not configured';
      }
      if (mode.endsWith('call')) fake.phone = false;
      if (mode.endsWith('cell')) fake.cell = false;
      if (mode.endsWith('network')) fake.network = false;
      if (mode.endsWith('airplane')) fake.airplane = true;
      if (mode.endsWith('provider')) fake.wa = 'Failed';
      await fire();
      expect(fake.calls, ['sms', 'whatsapp', 'call']);
      expect(c.outcome, 'Partial failure');
      expect(
        getLog(),
        contains(
          mode.endsWith('provider')
              ? 'Failed'
              : fake.wa == 'Not configured'
              ? 'Not configured'
              : 'Unavailable',
        ),
      );
    });
  }
  test('020 timeout permits direct call', () async {
    await start();
    fake.timeout = true;
    await fire();
    await Future<void>.delayed(const Duration(milliseconds: 2020));
    expect(fake.calls.last, 'call');
    expect(getLog(), contains('Outcome unknown'));
  });
  test('027 chosen subscription passed only to SMS', () async {
    await start();
    c.options['sim'] = 4;
    await fire();
    expect(fake.args.first['sim'], 4);
    expect(fake.args.last['sim'], isNull);
  });
  test('029 032 no replay on controller recreation', () async {
    await start();
    await fire();
    final fresh = SosController(
      repository: repo,
      transport: fake,
      locationService: MissingLocation(),
    );
    await Future<void>.delayed(Duration.zero);
    expect(fresh.sosState, SosState.idle);
    expect(fake.calls.length, 3);
    fresh.dispose();
  });
  test('015 failed SMS still tries WhatsApp and direct call', () async {
    await start();
    fake.fail = true;
    await fire();
    expect(getLog(), contains('SMS 1: Failed'));
    expect(fake.calls, ['sms', 'whatsapp', 'call']);
  });
  test(
    '016 long SMS submitted once per recipient for native splitting',
    () async {
      await start();
      await fire();
      expect(fake.args.first['message'].toString().length, greaterThan(160));
      expect(fake.calls.where((e) => e == 'sms'), hasLength(1));
    },
  );
  test('028 account change during countdown invalidates activation', () async {
    await start();
    c.triggerSos();
    c.refreshForUser('other');
    await Future<void>.delayed(Duration.zero);
    expect(c.sosState, SosState.idle);
    expect(fake.calls, isEmpty);
  });
  test('simulation bypasses all transports', () async {
    await start();
    c.options['test'] = true;
    await fire();
    expect(fake.calls, isEmpty);
    expect(c.outcome, contains('Simulation'));
  });
  testWidgets('037 038 small width and large text', (tester) async {
    final controller = SosController(
      repository: TestRepository(primary),
      transport: FakeChannels(),
      locationService: MissingLocation(),
    );
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: const SizedBox(width: 190, child: DashboardSos()),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('SOS · TEST'), findsOneWidget);
    expect(tester.takeException(), isNull);
    controller.dispose();
  });

  testWidgets(
    '039 actual dashboard reserves separate SOS and navigation areas',
    (tester) async {
      tester.view.physicalSize = const Size(360, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ProfileController(MockUserRepository()),
            ),
            ChangeNotifierProvider(
              create: (_) => SosController(
                repository: TestRepository(primary),
                transport: FakeChannels(),
                locationService: MissingLocation(),
              ),
            ),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pump();
      expect(find.byType(DashboardSos), findsOneWidget);
      final button = tester.getRect(find.byType(DashboardSos));
      expect(
        button.top,
        greaterThan(tester.getRect(find.byType(RmScrollBody)).bottom),
      );
      expect(button.bottom, lessThan(700 - 88));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    },
  );
  test('030 event and channel history round trip', () async {
    await start();
    await fire();
    final event = c.currentSosEvent!;
    final reloaded = SosEventModel.fromMap(event.toMap());
    expect(reloaded.contactAttempts, event.contactAttempts);
    expect(reloaded.id, event.id);
  });
  test('028 simulation of application background during dispatch', () async {
    await start();
    c.triggerImmediateSos();
    TestWidgetsFlutterBinding.ensureInitialized()
        .handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await Future<void>.delayed(Duration.zero);
    TestWidgetsFlutterBinding.ensureInitialized()
        .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(fake.calls, ['sms', 'whatsapp', 'call']);
    expect(c.currentSosEvent, isNotNull);
  });
}
