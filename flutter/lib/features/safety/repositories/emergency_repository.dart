import 'package:sqflite/sqflite.dart';
import '../../../core/errors/result.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/services/database_service.dart';
import '../models/emergency_contact_model.dart';
import '../models/sos_event_model.dart';

abstract class EmergencyRepository {
  Future<Result<List<EmergencyContact>>> getContacts({required String userId});
  Future<Result<EmergencyContact?>> getPrimaryContact({required String userId});
  Future<Result<EmergencyContact>> saveContact(EmergencyContact contact);
  Future<Result<bool>> deleteContact(String id, {required String userId});
  Future<Result<bool>> setPrimaryContact(String id, {required String userId});

  Future<Result<SosEventModel>> saveSosEvent(SosEventModel event);
  Future<Result<List<SosEventModel>>> getSosEvents({required String userId});
  Future<Result<SosEventModel?>> getActiveSosEvent({required String userId});
  Future<Result<SosEventModel>> updateSosEvent(SosEventModel event);
}

class SqliteEmergencyRepository implements EmergencyRepository {
  // Called only at process startup, before any new activation is possible.
  static Future<int> recoverInterrupted(Database db) =>
      db.transaction((txn) async {
        final rows = await txn.query(
          'sos_events',
          where: "status IN ('countdown','initiated','active')",
        );
        var count = 0;
        for (final row in rows) {
          final event = SosEventModel.fromMap(row);
          final recovered = afterRestart(event);
          if (identical(recovered, event)) {
            continue;
          }
          count += await txn.update(
            'sos_events',
            {
              'status': recovered.status.name,
              'contact_attempts': recovered.toMap()['contact_attempts'],
            },
            where: 'id = ? AND user_id = ? AND status = ?',
            whereArgs: [event.id, event.userId, event.status.name],
          );
        }
        return count;
      });
  static SosEventModel afterRestart(SosEventModel event) {
    final attempts = event.contactAttempts;
    final pending =
        event.status == SosStatus.countdown ||
        event.status == SosStatus.initiated;
    if (!pending &&
        (event.status != SosStatus.active ||
            (attempts.isNotEmpty && attempts.first != 'Dispatching'))) {
      return event;
    }
    return event.copyWith(
      status: SosStatus.failed,
      contactAttempts: [
        pending
            ? 'Interrupted countdown · no automatic retry'
            : 'Interrupted · delivery unknown · no automatic retry',
        for (final line in attempts)
          if (line != 'Dispatching')
            line.replaceFirst(RegExp(r': Attempting$'), ': Outcome unknown'),
      ],
    );
  }

  Future<Database> get _db async => DatabaseService.instance.database;

  @override
  Future<Result<List<EmergencyContact>>> getContacts({
    required String userId,
  }) async {
    try {
      final db = await _db;
      final rows = await db.query(
        'emergency_contacts',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'is_primary DESC, name ASC',
      );
      final contacts = rows.map((r) => EmergencyContact.fromMap(r)).toList();
      return Result.success(contacts);
    } catch (e) {
      return Result.failure(
        StorageError('Failed to fetch emergency contacts: $e'),
      );
    }
  }

  @override
  Future<Result<EmergencyContact?>> getPrimaryContact({
    required String userId,
  }) async {
    try {
      final db = await _db;
      final rows = await db.query(
        'emergency_contacts',
        where: 'user_id = ? AND is_primary = 1',
        whereArgs: [userId],
        limit: 1,
      );
      if (rows.isEmpty) return Result.success(null);
      return Result.success(EmergencyContact.fromMap(rows.first));
    } catch (e) {
      return Result.failure(
        StorageError('Failed to fetch primary contact: $e'),
      );
    }
  }

  @override
  Future<Result<EmergencyContact>> saveContact(EmergencyContact contact) async {
    try {
      final db = await _db;

      final number = personalNumber(contact.phoneNumber);
      if (number == null) {
        return Result.failure(
          const ValidationError(
            'Use a personal mobile number with country code',
          ),
        );
      }
      final saved = await db.transaction((txn) async {
        final rows = await txn.query(
          'emergency_contacts',
          where: 'user_id = ? OR id = ?',
          whereArgs: [contact.userId, contact.id],
        );
        for (final row in rows) {
          if (row['user_id'] != contact.userId) {
            throw StateError('Contact belongs to another account');
          }
          if (row['id'] != contact.id &&
              personalNumber(row['phone_number'] as String) == number) {
            final existing = EmergencyContact.fromMap(row);
            if (!rows.any((r) => r['id'] == contact.id) &&
                existing.name == contact.name &&
                existing.relationship == contact.relationship &&
                existing.isPrimary == contact.isPrimary) {
              return existing;
            }
            throw StateError('Number already saved');
          }
        }
        final value = contact.copyWith(
          phoneNumber: number,
          isPrimary:
              contact.isPrimary ||
              rows.isEmpty ||
              rows.any((r) => r['id'] == contact.id && r['is_primary'] == 1),
        );
        if (value.isPrimary) {
          await txn.update(
            'emergency_contacts',
            {'is_primary': 0},
            where: 'user_id = ?',
            whereArgs: [contact.userId],
          );
        }
        await txn.insert(
          'emergency_contacts',
          value.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        return value;
      });
      return Result.success(saved);
    } catch (e) {
      return Result.failure(
        StorageError('Failed to save emergency contact: $e'),
      );
    }
  }

  @override
  Future<Result<bool>> deleteContact(
    String id, {
    required String userId,
  }) async {
    try {
      final db = await _db;
      final count = await db.delete(
        'emergency_contacts',
        where: 'id = ? AND user_id = ?',
        whereArgs: [id, userId],
      );
      return Result.success(count > 0);
    } catch (e) {
      return Result.failure(
        StorageError('Failed to delete emergency contact: $e'),
      );
    }
  }

  @override
  Future<Result<bool>> setPrimaryContact(
    String id, {
    required String userId,
  }) async {
    try {
      final db = await _db;
      await db.transaction((txn) async {
        if ((await txn.query(
          'emergency_contacts',
          where: 'id = ? AND user_id = ?',
          whereArgs: [id, userId],
        )).isEmpty) {
          throw StateError('Unknown contact');
        }
        await txn.update(
          'emergency_contacts',
          {'is_primary': 0},
          where: 'user_id = ?',
          whereArgs: [userId],
        );
        await txn.update(
          'emergency_contacts',
          {'is_primary': 1},
          where: 'id = ? AND user_id = ?',
          whereArgs: [id, userId],
        );
      });
      return Result.success(true);
    } catch (e) {
      return Result.failure(StorageError('Failed to set primary contact: $e'));
    }
  }

  @override
  Future<Result<SosEventModel>> saveSosEvent(SosEventModel event) async {
    try {
      final db = await _db;
      await db.insert(
        'sos_events',
        event.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return Result.success(event);
    } catch (e) {
      return Result.failure(StorageError('Failed to save SOS event: $e'));
    }
  }

  @override
  Future<Result<List<SosEventModel>>> getSosEvents({
    required String userId,
  }) async {
    try {
      final db = await _db;
      final rows = await db.query(
        'sos_events',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'started_at DESC',
      );
      final events = rows.map((r) => SosEventModel.fromMap(r)).toList();
      return Result.success(events);
    } catch (e) {
      return Result.failure(StorageError('Failed to fetch SOS events: $e'));
    }
  }

  @override
  Future<Result<SosEventModel?>> getActiveSosEvent({
    required String userId,
  }) async {
    try {
      final db = await _db;
      final rows = await db.query(
        'sos_events',
        where: "user_id = ? AND status IN ('initiated', 'countdown', 'active')",
        whereArgs: [userId],
        orderBy: 'started_at DESC',
        limit: 1,
      );
      if (rows.isEmpty) return Result.success(null);
      return Result.success(SosEventModel.fromMap(rows.first));
    } catch (e) {
      return Result.failure(
        StorageError('Failed to fetch active SOS event: $e'),
      );
    }
  }

  @override
  Future<Result<SosEventModel>> updateSosEvent(SosEventModel event) async {
    try {
      final db = await _db;
      await db.update(
        'sos_events',
        event.toMap(),
        where: 'id = ? AND user_id = ?',
        whereArgs: [event.id, event.userId],
      );
      return Result.success(event);
    } catch (e) {
      return Result.failure(StorageError('Failed to update SOS event: $e'));
    }
  }
}
