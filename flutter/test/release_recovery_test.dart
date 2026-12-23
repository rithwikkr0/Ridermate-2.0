import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:ridermate/core/services/database_service.dart';
import 'package:ridermate/features/safety/repositories/emergency_repository.dart';
import 'package:ridermate/features/safety/models/sos_event_model.dart';
import 'package:ridermate/features/auth/services/sqlite_auth_service.dart';
import 'package:ridermate/features/auth/controllers/auth_controller.dart';
import 'package:ridermate/features/auth/services/session_service.dart';
import 'package:ridermate/features/auth/models/auth_state.dart';
import 'package:ridermate/features/auth/services/mock_auth_service.dart';

class NoSession implements SessionService {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected session change');
}

void main() {
  test(
    'RM-002 cancel and retry leave the signed in account unchanged',
    () async {
      var tries = 0;
      final service = SqliteAuthService(
        DatabaseService.instance,
        chooseAccount: () async {
          tries++;
          return null;
        },
      );
      final controller = AuthController(
        service,
        NoSession(),
        onUserChanged: (_) => fail('switched account'),
      );
      controller.stateModel = AuthState.loggedIn(
        MockAuthService.mockUser,
        'local',
      );
      for (var i = 0; i < 2; i++) {
        final result = await controller.loginWithGoogle();
        expect(result.errorOrNull?.message, contains('cancelled'));
        expect(controller.currentUser, same(MockAuthService.mockUser));
        expect(controller.isLoggedIn, isTrue);
      }
      expect(tries, 2);
    },
  );
  test('RM-002 chooser exception creates no guest session', () async {
    final controller = AuthController(
      SqliteAuthService(
        DatabaseService.instance,
        chooseAccount: () async => throw Exception(),
      ),
      NoSession(),
    );
    expect((await controller.loginWithGoogle()).isFailure, isTrue);
    expect(controller.currentUser, isNull);
    expect(controller.isLoggedIn, isFalse);
  });
  test('RM-015 invalid provider responses fail closed', () {
    const email = 'qa@example.invalid';
    final payload = {
      'access_token': 'fixture',
      'token_type': 'bearer',
      'user': {'email': email},
    };
    expect(SqliteAuthService.verifiedAccount(payload, email), isTrue);
    for (final bad in [
      null,
      {},
      [],
      {...payload, 'access_token': ''},
      {
        ...payload,
        'user': {'email': 'other'},
      },
      {...payload, 'token_type': 'unsupported'},
    ]) {
      expect(SqliteAuthService.verifiedAccount(bad, email), isFalse);
    }
  });
  test('Unconfigured reset and verification cannot report success', () async {
    final s = SqliteAuthService(DatabaseService.instance);
    expect((await s.verifyOtp('test', '123456')).isFailure, isTrue);
    expect((await s.verifyPhoneOtp('test', '123456')).isFailure, isTrue);
    expect((await s.sendPhoneOtp('test')).isFailure, isTrue);
    expect((await s.sendPasswordReset('qa@example.invalid')).isFailure, isTrue);
  });
  for (final stage in [
    'countdown',
    'SMS 0',
    'WhatsApp',
    'Call',
    'before call',
    'finished',
    'cancelled',
    'completed',
  ]) {
    test(
      'RM-017 SQLite restart at $stage never replays or rewrites terminal outcomes',
      () async {
        sqfliteFfiInit();
        final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
        addTearDown(db.close);
        await db.execute(
          'CREATE TABLE sos_events (id TEXT PRIMARY KEY,user_id TEXT,status TEXT,contact_attempts TEXT)',
        );
        final terminal = ['finished', 'cancelled', 'completed'].contains(stage);
        final status = stage == 'finished'
            ? 'active'
            : terminal || stage == 'countdown'
            ? stage
            : 'active';
        final lines = terminal
            ? '["Submitted"]'
            : stage == 'countdown'
            ? '[]'
            : stage == 'before call'
            ? '["Dispatching","SMS 0: Submitted"]'
            : '["Dispatching","$stage: Attempting"]';
        await db.insert('sos_events', {
          'id': 'qa',
          'user_id': 'fixture',
          'status': status,
          'contact_attempts': lines,
        });
        expect(
          await SqliteEmergencyRepository.recoverInterrupted(db),
          terminal ? 0 : 1,
        );
        expect(await SqliteEmergencyRepository.recoverInterrupted(db), 0);
        final event = SosEventModel.fromMap(
          (await db.query('sos_events')).single,
        );
        expect(event.status.name, terminal ? status : 'failed');
        expect(
          event.contactAttempts.first,
          terminal ? 'Submitted' : startsWith('Interrupted'),
        );
        if (stage == 'before call') {
          expect(event.contactAttempts.last, 'SMS 0: Submitted');
        }
        if (lines.contains('Attempting')) {
          expect(event.contactAttempts.last, '$stage: Outcome unknown');
        }
      },
    );
  }
}
