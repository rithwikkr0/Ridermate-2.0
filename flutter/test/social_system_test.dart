import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ridermate/core/services/database_service.dart';
import 'package:ridermate/features/community/models/friend_model.dart';
import 'package:ridermate/features/community/models/post_model.dart';
import 'package:ridermate/features/community/models/comment_model.dart';
import 'package:ridermate/features/community/repositories/sqlite_friend_repository.dart';
import 'package:ridermate/features/community/repositories/sqlite_post_repository.dart';
import 'package:ridermate/features/community/services/invitation_service.dart';
import 'package:ridermate/features/community/controllers/community_controller.dart';
import 'package:ridermate/features/community/models/squad_model.dart';
import 'package:ridermate/features/community/repositories/sqlite_squad_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    SharedPreferences.setMockInitialValues({});
  });

  group('RiderMate 2.0 Social System Master QA Suite (30 Scenarios)', () {
    late SqliteFriendRepository friendRepo;
    late SqlitePostRepository postRepo;
    late InvitationService inviteService;
    late SqliteSquadRepository squadRepo;

    setUp(() async {
      final db = await DatabaseService.instance.database;

      // Clean tables
      await db.execute('DROP TABLE IF EXISTS group_ride_members');
      await db.execute('DROP TABLE IF EXISTS group_rides');
      await db.execute('DROP TABLE IF EXISTS squad_members');
      await db.execute('DROP TABLE IF EXISTS squads');
      await db.execute('DROP TABLE IF EXISTS comments');
      await db.execute('DROP TABLE IF EXISTS post_likes');
      await db.execute('DROP TABLE IF EXISTS saved_posts');
      await db.execute('DROP TABLE IF EXISTS social_posts');
      await db.execute('DROP TABLE IF EXISTS blocked_users');
      await db.execute('DROP TABLE IF EXISTS user_invitations');
      await db.execute('DROP TABLE IF EXISTS friend_requests');
      await db.execute('DROP TABLE IF EXISTS friendships');
      await db.execute('DROP TABLE IF EXISTS users');

      // Create schema
      await db.execute('''
        CREATE TABLE users (
          id           TEXT PRIMARY KEY,
          email        TEXT NOT NULL,
          username     TEXT NOT NULL,
          full_name    TEXT NOT NULL,
          phone        TEXT NOT NULL DEFAULT '',
          photo_url    TEXT NOT NULL DEFAULT '',
          bio          TEXT NOT NULL DEFAULT '',
          rider_level  TEXT NOT NULL DEFAULT 'Novice',
          xp           INTEGER NOT NULL DEFAULT 0,
          distance_km  REAL NOT NULL DEFAULT 0.0,
          total_rides  INTEGER NOT NULL DEFAULT 0,
          achievements TEXT NOT NULL DEFAULT '[]',
          preferences  TEXT NOT NULL DEFAULT '{}',
          password_hash TEXT NOT NULL DEFAULT '',
          created_at   TEXT NOT NULL,
          updated_at   TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE friendships (
          id         TEXT PRIMARY KEY,
          user_id    TEXT NOT NULL,
          friend_id  TEXT NOT NULL,
          status     TEXT NOT NULL DEFAULT 'accepted',
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE friend_requests (
          id          TEXT PRIMARY KEY,
          sender_id   TEXT NOT NULL,
          receiver_id TEXT NOT NULL,
          status      TEXT NOT NULL DEFAULT 'pending',
          created_at  TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE blocked_users (
          id              TEXT PRIMARY KEY,
          user_id         TEXT NOT NULL,
          blocked_user_id TEXT NOT NULL,
          created_at      TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE user_invitations (
          id              TEXT PRIMARY KEY,
          inviter_user_id TEXT NOT NULL,
          invite_code     TEXT NOT NULL UNIQUE,
          invitee_user_id TEXT,
          status          TEXT NOT NULL DEFAULT 'active',
          created_at      TEXT NOT NULL,
          redeemed_at     TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE social_posts (
          id            TEXT PRIMARY KEY,
          user_id       TEXT NOT NULL,
          author_name   TEXT NOT NULL,
          author_avatar TEXT NOT NULL DEFAULT '',
          type          TEXT NOT NULL DEFAULT 'text',
          caption       TEXT NOT NULL DEFAULT '',
          media_url     TEXT NOT NULL DEFAULT '',
          thumbnail_url TEXT NOT NULL DEFAULT '',
          ride_id       TEXT,
          memory_id     TEXT,
          privacy       TEXT NOT NULL DEFAULT 'friends',
          like_count    INTEGER NOT NULL DEFAULT 0,
          comment_count INTEGER NOT NULL DEFAULT 0,
          share_count   INTEGER NOT NULL DEFAULT 0,
          save_count    INTEGER NOT NULL DEFAULT 0,
          status        TEXT NOT NULL DEFAULT 'active',
          created_at    TEXT NOT NULL,
          updated_at    TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE post_likes (
          id         TEXT PRIMARY KEY,
          post_id    TEXT NOT NULL,
          user_id    TEXT NOT NULL,
          created_at TEXT NOT NULL,
          UNIQUE(post_id, user_id)
        )
      ''');

      await db.execute('''
        CREATE TABLE comments (
          id                TEXT PRIMARY KEY,
          post_id           TEXT NOT NULL,
          user_id           TEXT NOT NULL,
          author_name       TEXT NOT NULL,
          author_avatar     TEXT NOT NULL DEFAULT '',
          text              TEXT NOT NULL,
          parent_comment_id TEXT,
          created_at        TEXT NOT NULL,
          updated_at        TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE saved_posts (
          id         TEXT PRIMARY KEY,
          user_id    TEXT NOT NULL,
          post_id    TEXT NOT NULL,
          created_at TEXT NOT NULL,
          UNIQUE(user_id, post_id)
        )
      ''');

      await db.execute('''
        CREATE TABLE squads (
          id           TEXT PRIMARY KEY,
          creator_id   TEXT NOT NULL,
          name         TEXT NOT NULL,
          description  TEXT NOT NULL DEFAULT '',
          avatar_url   TEXT NOT NULL DEFAULT '',
          member_count INTEGER NOT NULL DEFAULT 1,
          is_private   INTEGER NOT NULL DEFAULT 0,
          invite_code  TEXT NOT NULL UNIQUE,
          created_at   TEXT NOT NULL,
          updated_at   TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE squad_members (
          id        TEXT PRIMARY KEY,
          squad_id  TEXT NOT NULL,
          user_id   TEXT NOT NULL,
          role      TEXT NOT NULL DEFAULT 'member',
          joined_at TEXT NOT NULL,
          UNIQUE(squad_id, user_id)
        )
      ''');

      await db.execute('''
        CREATE TABLE group_rides (
          id             TEXT PRIMARY KEY,
          squad_id       TEXT,
          creator_id     TEXT NOT NULL,
          title          TEXT NOT NULL,
          description    TEXT NOT NULL DEFAULT '',
          start_time     TEXT NOT NULL,
          start_location TEXT NOT NULL DEFAULT '',
          destination    TEXT NOT NULL DEFAULT '',
          status         TEXT NOT NULL DEFAULT 'upcoming',
          privacy        TEXT NOT NULL DEFAULT 'squad',
          created_at     TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE group_ride_members (
          id                  TEXT PRIMARY KEY,
          group_ride_id       TEXT NOT NULL,
          user_id             TEXT NOT NULL,
          status              TEXT NOT NULL DEFAULT 'joined',
          is_sharing_location INTEGER NOT NULL DEFAULT 0,
          last_latitude       REAL,
          last_longitude      REAL,
          last_updated        TEXT,
          UNIQUE(group_ride_id, user_id)
        )
      ''');

      // Seed Users
      final now = DateTime.now().toIso8601String();
      await db.insert('users', {
        'id': 'user_A',
        'email': 'alex@ridermate.com',
        'username': 'alex_r',
        'full_name': 'Alex Rivera',
        'phone': '+15551234567',
        'created_at': now,
        'updated_at': now,
      });

      await db.insert('users', {
        'id': 'user_B',
        'email': 'sarah@ridermate.com',
        'username': 'sarah_c',
        'full_name': 'Sarah Chen',
        'phone': '+15559876543',
        'created_at': now,
        'updated_at': now,
      });

      await db.insert('users', {
        'id': 'user_C',
        'email': 'rahul@ridermate.com',
        'username': 'rahul_k',
        'full_name': 'Rahul Kumar',
        'phone': '+919876543210',
        'created_at': now,
        'updated_at': now,
      });

      friendRepo = SqliteFriendRepository();
      postRepo = SqlitePostRepository();
      inviteService = InvitationService();
      squadRepo = SqliteSquadRepository();
    });

    // 1. Friend Request Send
    test('1. test_friend_request_send', () async {
      final res = await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      expect(res.isSuccess, true);

      final reqs = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      expect(reqs.length, 1);
      expect(reqs.first.senderId, 'user_A');
      expect(reqs.first.senderName, 'Alex Rivera');
    });

    // 2. Friend Request Accept
    test('2. test_friend_request_accept', () async {
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      final reqs = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      final reqId = reqs.first.id;

      final acceptRes = await friendRepo.acceptFriendRequest(requestId: reqId, userId: 'user_B');
      expect(acceptRes.isSuccess, true);

      final friendsA = (await friendRepo.getFriends(userId: 'user_A')).dataOrNull!;
      final friendsB = (await friendRepo.getFriends(userId: 'user_B')).dataOrNull!;

      expect(friendsA.length, 1);
      expect(friendsA.first.friendId, 'user_B');
      expect(friendsB.length, 1);
      expect(friendsB.first.friendId, 'user_A');
    });

    // 3. Friend Request Reject
    test('3. test_friend_request_reject', () async {
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      final reqs = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      final reqId = reqs.first.id;

      final rejectRes = await friendRepo.rejectFriendRequest(requestId: reqId);
      expect(rejectRes.isSuccess, true);

      final pendingAfter = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      expect(pendingAfter.isEmpty, true);
    });

    // 4. Friend Request Cancel
    test('4. test_friend_request_cancel', () async {
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      final sentBefore = (await friendRepo.getSentRequests(userId: 'user_A')).dataOrNull!;
      expect(sentBefore.length, 1);

      final cancelRes = await friendRepo.cancelFriendRequest(requestId: sentBefore.first.id, senderId: 'user_A');
      expect(cancelRes.isSuccess, true);

      final sentAfter = (await friendRepo.getSentRequests(userId: 'user_A')).dataOrNull!;
      expect(sentAfter.isEmpty, true);
    });

    // 5. Unfriend
    test('5. test_friend_unfriend', () async {
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      final reqs = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      await friendRepo.acceptFriendRequest(requestId: reqs.first.id, userId: 'user_B');

      final removeRes = await friendRepo.removeFriend(userId: 'user_A', friendId: 'user_B');
      expect(removeRes.isSuccess, true);

      final friendsA = (await friendRepo.getFriends(userId: 'user_A')).dataOrNull!;
      final friendsB = (await friendRepo.getFriends(userId: 'user_B')).dataOrNull!;
      expect(friendsA.isEmpty, true);
      expect(friendsB.isEmpty, true);
    });

    // 6. Block User
    test('6. test_friend_block', () async {
      // Establish friendship first
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      final reqs = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      await friendRepo.acceptFriendRequest(requestId: reqs.first.id, userId: 'user_B');

      final blockRes = await friendRepo.blockUser(userId: 'user_A', targetId: 'user_B');
      expect(blockRes.isSuccess, true);

      // Friends list must be cleared
      final friendsA = (await friendRepo.getFriends(userId: 'user_A')).dataOrNull!;
      expect(friendsA.isEmpty, true);

      // Status must be BLOCKED
      final status = (await friendRepo.getRelationshipStatus(currentUserId: 'user_A', targetUserId: 'user_B')).dataOrNull!;
      expect(status, FriendshipStatus.blocked);
    });

    // 7. Unblock User
    test('7. test_friend_unblock', () async {
      await friendRepo.blockUser(userId: 'user_A', targetId: 'user_B');
      final unblockRes = await friendRepo.unblockUser(userId: 'user_A', targetId: 'user_B');
      expect(unblockRes.isSuccess, true);

      final status = (await friendRepo.getRelationshipStatus(currentUserId: 'user_A', targetUserId: 'user_B')).dataOrNull!;
      expect(status, FriendshipStatus.none);
    });

    // 8. Search Username
    test('8. test_friend_search_username', () async {
      final res = await friendRepo.searchUsers(query: 'sarah_c', currentUserId: 'user_A');
      expect(res.isSuccess, true);
      expect(res.dataOrNull?.length, 1);
      expect(res.dataOrNull?.first['id'], 'user_B');
    });

    // 9. Search Full Name
    test('9. test_friend_search_name', () async {
      final res = await friendRepo.searchUsers(query: 'Rahul Kumar', currentUserId: 'user_A');
      expect(res.isSuccess, true);
      expect(res.dataOrNull?.length, 1);
      expect(res.dataOrNull?.first['id'], 'user_C');
    });

    // 10. Search Phone
    test('10. test_friend_search_phone', () async {
      final res = await friendRepo.searchUsers(query: '9876543', currentUserId: 'user_A');
      expect(res.isSuccess, true);
      // Matches Sarah and Rahul
      expect(res.dataOrNull?.isNotEmpty, true);
    });

    // 11. Prevent Self-Friend
    test('11. test_prevent_self_friend', () async {
      final res = await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_A');
      expect(res.isSuccess, false);
      expect(res.error?.message.contains('Cannot send friend request to yourself'), true);
    });

    // 12. Prevent Duplicate Request
    test('12. test_prevent_duplicate_request', () async {
      final res1 = await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      expect(res1.isSuccess, true);

      final res2 = await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      expect(res2.isSuccess, true); // Idempotent

      final reqs = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      expect(reqs.length, 1); // Exactly one request
    });

    // 13. Blocked User Hidden from Search
    test('13. test_blocked_user_hidden_from_search', () async {
      await friendRepo.blockUser(userId: 'user_A', targetId: 'user_B');

      final searchFromA = (await friendRepo.searchUsers(query: 'sarah', currentUserId: 'user_A')).dataOrNull!;
      expect(searchFromA.isEmpty, true);

      final searchFromB = (await friendRepo.searchUsers(query: 'alex', currentUserId: 'user_B')).dataOrNull!;
      expect(searchFromB.isEmpty, true);
    });

    // 14. Feed Post Creation
    test('14. test_feed_post_creation', () async {
      final post = PostModel(
        id: 'post_1',
        userId: 'user_A',
        authorName: 'Alex Rivera',
        caption: 'Morning mountain ride!',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final createRes = await postRepo.createPost(post);
      expect(createRes.isSuccess, true);

      final fetched = (await postRepo.getPostById('post_1', currentUserId: 'user_A')).dataOrNull!;
      expect(fetched.caption, 'Morning mountain ride!');
    });

    // 15. Feed Post Like / Unlike (Idempotent)
    test('15. test_feed_post_like_unlike', () async {
      final post = PostModel(
        id: 'post_like_1',
        userId: 'user_A',
        authorName: 'Alex Rivera',
        caption: 'Testing likes',
        privacy: PostPrivacy.public,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await postRepo.createPost(post);

      // Like
      final likeRes = await postRepo.toggleLike(postId: 'post_like_1', userId: 'user_B');
      expect(likeRes.isSuccess, true);
      expect(likeRes.dataOrNull, true);

      var p = (await postRepo.getPostById('post_like_1', currentUserId: 'user_B')).dataOrNull!;
      expect(p.likeCount, 1);
      expect(p.isLikedByMe, true);

      // Unlike
      final unlikeRes = await postRepo.toggleLike(postId: 'post_like_1', userId: 'user_B');
      expect(unlikeRes.isSuccess, true);
      expect(unlikeRes.dataOrNull, false);

      p = (await postRepo.getPostById('post_like_1', currentUserId: 'user_B')).dataOrNull!;
      expect(p.likeCount, 0);
      expect(p.isLikedByMe, false);
    });

    // 16. Comments Add / Delete
    test('16. test_feed_post_comment_add_delete', () async {
      final post = PostModel(
        id: 'post_c_1',
        userId: 'user_A',
        authorName: 'Alex Rivera',
        caption: 'Leave a comment',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await postRepo.createPost(post);

      final comment = CommentModel(
        id: 'c_1',
        postId: 'post_c_1',
        userId: 'user_B',
        authorName: 'Sarah Chen',
        text: 'Awesome ride!',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final addRes = await postRepo.addComment(comment);
      expect(addRes.isSuccess, true);

      var comments = (await postRepo.getComments('post_c_1')).dataOrNull!;
      expect(comments.length, 1);
      expect(comments.first.text, 'Awesome ride!');

      // Delete comment
      final delRes = await postRepo.deleteComment('c_1', currentUserId: 'user_B');
      expect(delRes.isSuccess, true);

      comments = (await postRepo.getComments('post_c_1')).dataOrNull!;
      expect(comments.isEmpty, true);
    });

    // 17. Saved Posts
    test('17. test_feed_post_save', () async {
      final post = PostModel(
        id: 'post_s_1',
        userId: 'user_A',
        authorName: 'Alex Rivera',
        caption: 'Save this post',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await postRepo.createPost(post);

      final saveRes = await postRepo.toggleSave(postId: 'post_s_1', userId: 'user_B');
      expect(saveRes.isSuccess, true);
      expect(saveRes.dataOrNull, true);

      final saved = (await postRepo.getSavedPosts(userId: 'user_B')).dataOrNull!;
      expect(saved.length, 1);
      expect(saved.first.id, 'post_s_1');
    });

    // 18. Feed Privacy: Friends Only
    test('18. test_feed_privacy_friends_only', () async {
      final post = PostModel(
        id: 'post_priv_friends',
        userId: 'user_A',
        authorName: 'Alex Rivera',
        caption: 'Friends only secret',
        privacy: PostPrivacy.friends,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await postRepo.createPost(post);

      // Not friends yet -> user_B feed must NOT see it
      var feedB = (await postRepo.getFeed(currentUserId: 'user_B')).dataOrNull!;
      expect(feedB.any((p) => p.id == 'post_priv_friends'), false);

      // Make friends
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      final reqs = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      await friendRepo.acceptFriendRequest(requestId: reqs.first.id, userId: 'user_B');

      // Now friends -> user_B feed MUST see it
      feedB = (await postRepo.getFeed(currentUserId: 'user_B')).dataOrNull!;
      expect(feedB.any((p) => p.id == 'post_priv_friends'), true);
    });

    // 19. Feed Privacy: Public
    test('19. test_feed_privacy_public', () async {
      final post = PostModel(
        id: 'post_pub_1',
        userId: 'user_A',
        authorName: 'Alex Rivera',
        caption: 'Public announcement',
        privacy: PostPrivacy.public,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await postRepo.createPost(post);

      // Non-friend user_C can see public post
      final feedC = (await postRepo.getFeed(currentUserId: 'user_C')).dataOrNull!;
      expect(feedC.any((p) => p.id == 'post_pub_1'), true);
    });

    // 20. Invite Generation & Redemption
    test('20. test_invite_generation_and_redemption', () async {
      final code = await inviteService.getOrCreateInviteCode('user_A');
      expect(code.startsWith('RM-'), true);

      final resolveRes = await inviteService.resolveInvite(code);
      expect(resolveRes.isSuccess, true);
      expect(resolveRes.dataOrNull?['inviter_id'], 'user_A');

      // User C redeems User A's invite
      final redeemRes = await inviteService.redeemInvite(inviteCode: code, newUserId: 'user_C');
      expect(redeemRes.isSuccess, true);

      // Both must be friends now
      final friendsA = (await friendRepo.getFriends(userId: 'user_A')).dataOrNull!;
      final friendsC = (await friendRepo.getFriends(userId: 'user_C')).dataOrNull!;
      expect(friendsA.any((f) => f.friendId == 'user_C'), true);
      expect(friendsC.any((f) => f.friendId == 'user_A'), true);
    });

    // 21. Invite Self-Prevention
    test('21. test_invite_self_prevention', () async {
      final code = await inviteService.getOrCreateInviteCode('user_A');
      final res = await inviteService.redeemInvite(inviteCode: code, newUserId: 'user_A');
      expect(res.isSuccess, false);
      expect(res.error?.message.contains('cannot use your own invite code'), true);
    });

    // 22. Multi-User Isolation
    test('22. test_multi_user_isolation', () async {
      final controller = CommunityController(
        friendRepo: friendRepo,
        postRepo: postRepo,
      );

      // Switch to User A
      await controller.refreshForUser('user_A', userName: 'Alex Rivera');
      expect(controller.currentUserId, 'user_A');

      // Create a private post for User A
      await controller.createPost(
        caption: 'User A private note',
        privacy: PostPrivacy.private,
      );
      expect(controller.feedPosts.length, 1);

      // Switch to User B -> Cache flushed, User A's private post is NOT visible
      await controller.refreshForUser('user_B', userName: 'Sarah Chen');
      expect(controller.currentUserId, 'user_B');
      expect(controller.feedPosts.any((p) => p.caption == 'User A private note'), false);
    });

    // 23. Mutual Friendship Status (7 Relationship States)
    test('23. test_mutual_friendship_status', () async {
      // 1. None
      var status = (await friendRepo.getRelationshipStatus(currentUserId: 'user_A', targetUserId: 'user_B')).dataOrNull!;
      expect(status, FriendshipStatus.none);

      // 2. Following (A follows B)
      await friendRepo.followUser(followerId: 'user_A', followedId: 'user_B');
      status = (await friendRepo.getRelationshipStatus(currentUserId: 'user_A', targetUserId: 'user_B')).dataOrNull!;
      expect(status, FriendshipStatus.following);

      // From B's perspective towards A -> FollowedBy
      var statusB = (await friendRepo.getRelationshipStatus(currentUserId: 'user_B', targetUserId: 'user_A')).dataOrNull!;
      expect(statusB, FriendshipStatus.followedBy);

      // 3. Mutual (B follows back A)
      await friendRepo.followUser(followerId: 'user_B', followedId: 'user_A');
      status = (await friendRepo.getRelationshipStatus(currentUserId: 'user_A', targetUserId: 'user_B')).dataOrNull!;
      expect(status, FriendshipStatus.mutual);
      expect(status.isMutual, true);

      // 4. Request Sent & Request Received
      await friendRepo.removeFriend(userId: 'user_A', friendId: 'user_C');
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_C');

      status = (await friendRepo.getRelationshipStatus(currentUserId: 'user_A', targetUserId: 'user_C')).dataOrNull!;
      expect(status, FriendshipStatus.requestSent);

      var statusC = (await friendRepo.getRelationshipStatus(currentUserId: 'user_C', targetUserId: 'user_A')).dataOrNull!;
      expect(statusC, FriendshipStatus.requestReceived);

      // 5. Blocked
      await friendRepo.blockUser(userId: 'user_A', targetId: 'user_C');
      status = (await friendRepo.getRelationshipStatus(currentUserId: 'user_A', targetUserId: 'user_C')).dataOrNull!;
      expect(status, FriendshipStatus.blocked);
      expect(status.isBlocked, true);
    });

    // 24. Suggested Users Filtering
    test('24. test_suggested_users_filters_existing_friends_and_blocked', () async {
      final db = await DatabaseService.instance.database;
      final now = DateTime.now().toIso8601String();
      await db.insert('users', {
        'id': 'user_D',
        'email': 'david@ridermate.com',
        'username': 'david_m',
        'full_name': 'David Miller',
        'phone': '+15554443333',
        'created_at': now,
        'updated_at': now,
      });

      // A & B are friends
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');
      final reqs = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      await friendRepo.acceptFriendRequest(requestId: reqs.first.id, userId: 'user_B');

      // A blocks C
      await friendRepo.blockUser(userId: 'user_A', targetId: 'user_C');

      final controller = CommunityController(
        friendRepo: friendRepo,
        postRepo: postRepo,
      );
      await controller.refreshForUser('user_A');

      // Suggested users should not include A (self), B (friend), or C (blocked)
      expect(controller.suggestedUsers.any((u) => u['id'] == 'user_A'), false);
      expect(controller.suggestedUsers.any((u) => u['id'] == 'user_B'), false);
      expect(controller.suggestedUsers.any((u) => u['id'] == 'user_C'), false);
      // D is a valid stranger
      expect(controller.suggestedUsers.any((u) => u['id'] == 'user_D'), true);
    });

    // 25. Invite Code Double-Redemption Idempotency
    test('25. test_invite_code_double_redemption_idempotency', () async {
      final code = await inviteService.getOrCreateInviteCode('user_A');

      // First redemption by user_B
      final res1 = await inviteService.redeemInvite(inviteCode: code, newUserId: 'user_B');
      expect(res1.isSuccess, true);

      // Second redemption by same user_B must be rejected idempotently
      final res2 = await inviteService.redeemInvite(inviteCode: code, newUserId: 'user_B');
      expect(res2.isSuccess, false);
      expect(res2.error?.message.contains('already redeemed'), true);

      // Mutual friendship still intact
      final friendsA = (await friendRepo.getFriends(userId: 'user_A')).dataOrNull!;
      expect(friendsA.any((f) => f.friendId == 'user_B'), true);
    });

    // 26. Squad Creation & Owner Membership
    test('26. test_squad_create_and_owner_membership', () async {
      final squad = SquadModel(
        id: 'squad_test_1',
        creatorId: 'user_A',
        name: 'Thunder Riders',
        description: 'Weekend coastal runs',
        inviteCode: 'RM-THUN-1234',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final res = await squadRepo.createSquad(squad, creatorId: 'user_A');
      expect(res.isSuccess, true);
      expect(res.dataOrNull?.isMember, true);
      expect(res.dataOrNull?.role, 'owner');

      final members = (await squadRepo.getSquadMembers('squad_test_1')).dataOrNull!;
      expect(members.length, 1);
      expect(members.first.userId, 'user_A');
      expect(members.first.role, 'owner');
    });

    // 27. Squad Join & Leave Member Count
    test('27. test_squad_join_and_leave_member_count', () async {
      final squad = SquadModel(
        id: 'squad_test_2',
        creatorId: 'user_A',
        name: 'Apex Racers',
        description: 'Track days',
        inviteCode: 'RM-APEX-5678',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await squadRepo.createSquad(squad, creatorId: 'user_A');

      // User B joins
      final joinRes = await squadRepo.joinSquad(squadId: 'squad_test_2', userId: 'user_B');
      expect(joinRes.isSuccess, true);

      var squadObj = (await squadRepo.getSquadById('squad_test_2', currentUserId: 'user_B')).dataOrNull!;
      expect(squadObj.memberCount, 2);
      expect(squadObj.isMember, true);

      // User B leaves
      final leaveRes = await squadRepo.leaveSquad(squadId: 'squad_test_2', userId: 'user_B');
      expect(leaveRes.isSuccess, true);

      squadObj = (await squadRepo.getSquadById('squad_test_2', currentUserId: 'user_B')).dataOrNull!;
      expect(squadObj.memberCount, 1);
      expect(squadObj.isMember, false);
    });

    // 28. Group Ride Creation & Joining
    test('28. test_group_ride_create_and_join', () async {
      final ride = GroupRideModel(
        id: 'gride_test_1',
        creatorId: 'user_A',
        creatorName: 'Alex Rivera',
        title: 'Nandi Hills Sunrise Sprint',
        description: 'Early morning climb',
        startTime: DateTime.now().add(const Duration(days: 1)),
        startLocation: 'Hebbal Flyover',
        destination: 'Nandi Hills Viewpoint',
        createdAt: DateTime.now(),
      );

      final createRes = await squadRepo.createGroupRide(ride);
      expect(createRes.isSuccess, true);

      // User B joins
      final joinRes = await squadRepo.joinGroupRide(groupRideId: 'gride_test_1', userId: 'user_B');
      expect(joinRes.isSuccess, true);

      // User B fetches rides
      final rides = (await squadRepo.getGroupRides(currentUserId: 'user_B')).dataOrNull!;
      final myRide = rides.firstWhere((r) => r.id == 'gride_test_1');
      expect(myRide.isJoined, true);
      expect(myRide.memberCount, 2);
    });

    // 29. Group Ride Location Update Persistence
    test('29. test_group_ride_location_update_persistence', () async {
      final ride = GroupRideModel(
        id: 'gride_test_loc',
        creatorId: 'user_A',
        creatorName: 'Alex Rivera',
        title: 'GPS Tracking Ride',
        startTime: DateTime.now().add(const Duration(hours: 2)),
        createdAt: DateTime.now(),
      );
      await squadRepo.createGroupRide(ride);

      // Update location
      final updateRes = await squadRepo.updateGroupRideLocation(
        groupRideId: 'gride_test_loc',
        userId: 'user_A',
        lat: 12.9716,
        lng: 77.5946,
        isSharing: true,
      );
      expect(updateRes.isSuccess, true);

      // Verify in DB directly
      final db = await DatabaseService.instance.database;
      final rows = await db.query(
        'group_ride_members',
        where: 'group_ride_id = ? AND user_id = ?',
        whereArgs: ['gride_test_loc', 'user_A'],
      );
      expect(rows.isNotEmpty, true);
      expect((rows.first['last_latitude'] as num).toDouble(), 12.9716);
      expect(rows.first['is_sharing_location'], 1);
    });

    // 30. Friend Request Cancel by Users
    test('30. test_friend_request_cancel_by_users', () async {
      await friendRepo.sendFriendRequest(senderId: 'user_A', receiverId: 'user_B');

      final cancelRes = await friendRepo.cancelFriendRequestByUsers(senderId: 'user_A', receiverId: 'user_B');
      expect(cancelRes.isSuccess, true);

      final sent = (await friendRepo.getSentRequests(userId: 'user_A')).dataOrNull!;
      expect(sent.isEmpty, true);

      final pending = (await friendRepo.getPendingRequests(userId: 'user_B')).dataOrNull!;
      expect(pending.isEmpty, true);
    });
  });
}
