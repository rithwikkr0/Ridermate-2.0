import 'package:sqflite/sqflite.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/database_service.dart';
import '../../../core/notifications/services/notification_service.dart';

/// RiderMate 2.0 — Modern Friend Invitation & Referral Service
class InvitationService {
  final DatabaseService _dbService;

  InvitationService({DatabaseService? dbService})
      : _dbService = dbService ?? DatabaseService.instance;

  Future<Database> get _db async => await _dbService.database;

  /// Generates a human-friendly invite code for a user (e.g., RM-ABC123)
  static String formatInviteCode(String userId) {
    if (userId.isEmpty) return 'RM-PILOT1';
    final clean = userId.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    final token = clean.length >= 6 ? clean.substring(0, 6) : clean.padRight(6, 'X');
    return 'RM-$token';
  }

  /// Builds the shareable referral message including deep link and universal link
  String buildShareMessage({
    required String userId,
    required String userName,
    String? customCode,
  }) {
    final code = customCode ?? formatInviteCode(userId);
    return 'Join $userName on RiderMate — the ultimate motorcycle companion app! '
        'Download the app and enter invite code: $code during registration to connect with my squad: '
        'https://green-coast-00868c100.7.azurestaticapps.net/join?ref=$code';
  }

  /// Registers an active invite code in the database for the inviter
  Future<String> getOrCreateInviteCode(String userId) async {
    final code = formatInviteCode(userId);
    try {
      final db = await _db;
      final existing = await db.query(
        'user_invitations',
        where: 'inviter_user_id = ? AND invite_code = ?',
        whereArgs: [userId, code],
        limit: 1,
      );

      if (existing.isEmpty) {
        final now = DateTime.now().toIso8601String();
        await db.insert('user_invitations', {
          'id': 'inv_${DateTime.now().millisecondsSinceEpoch}_$userId',
          'inviter_user_id': userId,
          'invite_code': code,
          'status': 'active',
          'created_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
      return code;
    } catch (_) {
      return code;
    }
  }

  /// Resolves an invite code to the inviter user's profile card
  Future<Result<Map<String, dynamic>>> resolveInvite(String rawCode) async {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      return Result.failure(const ValidationError('Invite code cannot be empty'));
    }

    try {
      final db = await _db;

      // 1. Direct lookup in user_invitations table
      final invRows = await db.query(
        'user_invitations',
        where: 'invite_code = ?',
        whereArgs: [code],
        limit: 1,
      );

      String? inviterId;
      if (invRows.isNotEmpty) {
        inviterId = invRows.first['inviter_user_id'] as String?;
      }

      // 2. Token-based fallback matching if not found in invitations table
      if (inviterId == null || inviterId.isEmpty) {
        final allUsers = await db.query('users', limit: 100);
        for (final u in allUsers) {
          final uid = u['id'] as String;
          if (formatInviteCode(uid) == code) {
            inviterId = uid;
            break;
          }
        }
      }

      // 3. Fallback for demo code RM-PILOT1 or first seeded rider
      if ((inviterId == null || inviterId.isEmpty) && (code == 'RM-PILOT1' || code == 'RM-DEMO')) {
        final demoUsers = await db.query('users', limit: 1);
        if (demoUsers.isNotEmpty) {
          inviterId = demoUsers.first['id'] as String;
        }
      }

      if (inviterId == null || inviterId.isEmpty) {
        return Result.failure(const ValidationError('Invalid or expired invite code'));
      }

      final uRows = await db.query('users', where: 'id = ?', whereArgs: [inviterId], limit: 1);
      if (uRows.isEmpty) {
        return Result.failure(const ValidationError('Inviter account no longer exists'));
      }

      final user = uRows.first;
      return Result.success({
        'inviter_id': user['id'],
        'username': user['username'] ?? 'rider',
        'full_name': user['full_name'] ?? 'RiderMate Rider',
        'photo_url': user['photo_url'] ?? '',
        'bio': user['bio'] ?? 'Motorcycle Enthusiast on RiderMate 2.0',
        'rider_level': user['rider_level'] ?? 'Rider',
        'distance_km': (user['distance_km'] as num? ?? 0.0).toDouble(),
        'total_rides': (user['total_rides'] as num? ?? 0).toInt(),
        'invite_code': code,
      });
    } catch (e) {
      return Result.failure(StorageError('Failed to resolve invite: $e'));
    }
  }

  /// Redeems an invite code when a new or existing user accepts it
  Future<Result<bool>> redeemInvite({
    required String inviteCode,
    required String newUserId,
  }) async {
    final resolveRes = await resolveInvite(inviteCode);
    if (!resolveRes.isSuccess || resolveRes.dataOrNull == null) {
      return Result.failure(resolveRes.error ?? const ValidationError('Invalid invite code'));
    }

    final inviter = resolveRes.dataOrNull!;
    final inviterId = inviter['inviter_id'] as String;
    final inviterName = inviter['full_name'] as String? ?? 'RiderMate Friend';

    // Edge case: Self-invite prevention
    if (inviterId == newUserId) {
      return Result.failure(const ValidationError('You cannot use your own invite code'));
    }

    try {
      final db = await _db;

      // Fetch new user details for reciprocal notification
      final newUsers = await db.query('users', where: 'id = ?', whereArgs: [newUserId], limit: 1);
      final newUserName = newUsers.isNotEmpty
          ? (newUsers.first['full_name'] as String? ?? 'New Rider')
          : 'A new rider';

      final now = DateTime.now().toIso8601String();

      return await db.transaction((txn) async {
        // 1. Establish mutual friendship in both directions
        await txn.insert('friendships', {
          'id': 'fr_${inviterId}_$newUserId',
          'user_id': inviterId,
          'friend_id': newUserId,
          'status': 'accepted',
          'created_at': now,
          'updated_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.replace);

        await txn.insert('friendships', {
          'id': 'fr_${newUserId}_$inviterId',
          'user_id': newUserId,
          'friend_id': inviterId,
          'status': 'accepted',
          'created_at': now,
          'updated_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.replace);

        // 2. Record redeemed invitation
        await txn.insert('user_invitations', {
          'id': 'inv_${DateTime.now().millisecondsSinceEpoch}_$newUserId',
          'inviter_user_id': inviterId,
          'invite_code': inviteCode.trim().toUpperCase(),
          'invitee_user_id': newUserId,
          'status': 'redeemed',
          'created_at': now,
          'redeemed_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.replace);

        // 3. Emit reciprocal in-app notifications
        NotificationService.instance.notifySocial(
          title: '🎉 Friend Joined via Your Invite!',
          body: '$newUserName joined RiderMate using your invite code and is now connected with you.',
          entityId: newUserId,
          userId: inviterId,
        );

        NotificationService.instance.notifySocial(
          title: '🤝 Connected with $inviterName!',
          body: 'You and $inviterName are now mutual friends on RiderMate.',
          entityId: inviterId,
          userId: newUserId,
        );

        return Result.success(true);
      });
    } catch (e) {
      return Result.failure(StorageError('Failed to redeem invitation: $e'));
    }
  }
}
