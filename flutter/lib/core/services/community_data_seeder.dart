import 'package:sqflite/sqflite.dart';
import 'database_service.dart';

/// RiderMate 2.0 — Production Seed Data Engine
/// Populates rich, realistic community data, memories with geotags and images,
/// active social feed with comments/likes, friend lists, squads, and group rides.
class CommunityDataSeeder {
  static Future<void> seedAll({String? currentUserId}) async {
    try {
      final db = await DatabaseService.instance.database;
      final targetUserId = (currentUserId != null && currentUserId.isNotEmpty)
          ? currentUserId
          : 'default_user';

      final now = DateTime.now();
      final nowIso = now.toIso8601String();

      // ── 1. Seed Fellow Community Riders ────────────────────────────────────
      final riders = [
        {
          'id': 'user_arjun',
          'username': 'arjunk_ktm',
          'full_name': 'Arjun K.',
          'email': 'arjun@ridermate.app',
          'phone': '+919876543210',
          'photo_url': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
          'bio': 'Apex hunter | KTM Duke 390 ⚡ | Weekend Nandi Hills early bird',
          'rider_level': 'Expert',
          'xp': 4820,
          'distance_km': 4820.5,
          'total_rides': 86,
          'achievements': '["ach_night_rider", "ach_speed_master"]',
          'preferences': '{"bike": "KTM Duke 390"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 90)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_priya',
          'username': 'priya_ninja',
          'full_name': 'Priya Nair',
          'email': 'priya@ridermate.app',
          'phone': '+919876543211',
          'photo_url': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
          'bio': 'Kawasaki Ninja 400 🏍️ | Monsoon Western Ghats tourer | 100% safety streak',
          'rider_level': 'Pro',
          'xp': 6450,
          'distance_km': 6450.0,
          'total_rides': 112,
          'achievements': '["ach_century", "ach_safety_champion"]',
          'preferences': '{"bike": "Kawasaki Ninja 400"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 120)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_rahul',
          'username': 'rahul_gt650',
          'full_name': 'Rahul Sharma',
          'email': 'rahul@ridermate.app',
          'phone': '+919876543212',
          'photo_url': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
          'bio': 'Continental GT 650 Cafe Racer 🏁 | Gearhead & canyon carver',
          'rider_level': 'Advanced',
          'xp': 3910,
          'distance_km': 3910.0,
          'total_rides': 64,
          'achievements': '["ach_weekend_warrior"]',
          'preferences': '{"bike": "RE Continental GT 650"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 60)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_dhanush',
          'username': 'dhanush_adv',
          'full_name': 'Dhanush Raj',
          'email': 'dhanush@ridermate.app',
          'phone': '+919876543213',
          'photo_url': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
          'bio': 'BMW R1250 GS Adventure | Trans-Himalayan expedition rider',
          'rider_level': 'Legend',
          'xp': 18200,
          'distance_km': 18200.0,
          'total_rides': 230,
          'achievements': '["ach_iron_butt", "ach_mountain_master"]',
          'preferences': '{"bike": "BMW R1250 GS Adventure"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 200)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_vikram',
          'username': 'vikram_speed',
          'full_name': 'Vikram Singh',
          'email': 'vikram@ridermate.app',
          'phone': '+919876543214',
          'photo_url': 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=400',
          'bio': 'Triumph Speed 400 | City commuter & weekend road-tripper',
          'rider_level': 'Intermediate',
          'xp': 2150,
          'distance_km': 2150.0,
          'total_rides': 45,
          'achievements': '["ach_first_ride"]',
          'preferences': '{"bike": "Triumph Speed 400"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 45)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_ananya',
          'username': 'ananya_himalayan',
          'full_name': 'Ananya Sen',
          'email': 'ananya@ridermate.app',
          'phone': '+919876543215',
          'photo_url': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400',
          'bio': 'Royal Enfield Himalayan 450 🏔️ | Solo tourer & wilderness photographer',
          'rider_level': 'Master',
          'xp': 9300,
          'distance_km': 9300.0,
          'total_rides': 140,
          'achievements': '["ach_mountain_master", "ach_explorer"]',
          'preferences': '{"bike": "RE Himalayan 450"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 150)).toIso8601String(),
          'updated_at': nowIso,
        },
      ];

      for (final rider in riders) {
        await db.insert(
          'users',
          rider,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      // Also ensure default_user exists in users table so foreign keys pass
      await db.insert(
        'users',
        {
          'id': targetUserId,
          'username': 'you',
          'full_name': 'Rider Cockpit',
          'email': '$targetUserId@ridermate.app',
          'phone': '+919999999999',
          'photo_url': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=400',
          'bio': 'CircuitRider · High performance telemetry cockpit',
          'rider_level': 'Pro',
          'xp': 1250,
          'distance_km': 850.0,
          'total_rides': 24,
          'achievements': '["ach_first_ride"]',
          'preferences': '{}',
          'password_hash': 'demo',
          'created_at': nowIso,
          'updated_at': nowIso,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      // ── 2. Seed Friendships & Requests for Target User ─────────────────────
      // Mutual friends: Arjun K., Priya Nair, Rahul Sharma
      final mutualFriends = ['user_arjun', 'user_priya', 'user_rahul'];
      for (final friendId in mutualFriends) {
        await db.insert(
          'friendships',
          {
            'id': 'fs_${targetUserId}_$friendId',
            'user_id': targetUserId,
            'friend_id': friendId,
            'status': 'accepted',
            'created_at': now.subtract(const Duration(days: 14)).toIso8601String(),
            'updated_at': nowIso,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
        await db.insert(
          'friendships',
          {
            'id': 'fs_${friendId}_$targetUserId',
            'user_id': friendId,
            'friend_id': targetUserId,
            'status': 'accepted',
            'created_at': now.subtract(const Duration(days: 14)).toIso8601String(),
            'updated_at': nowIso,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }

      // Incoming request from Dhanush Raj (ready to Accept)
      await db.insert(
        'friend_requests',
        {
          'id': 'freq_dhanush_$targetUserId',
          'sender_id': 'user_dhanush',
          'receiver_id': targetUserId,
          'status': 'pending',
          'created_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      // Outgoing request from User to Vikram Singh (ready to see in Sent tab)
      await db.insert(
        'friend_requests',
        {
          'id': 'freq_${targetUserId}_vikram',
          'sender_id': targetUserId,
          'receiver_id': 'user_vikram',
          'status': 'pending',
          'created_at': now.subtract(const Duration(hours: 6)).toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );

      // ── 3. Seed Social Feed Posts, Comments, and Likes ─────────────────────
      final postCountRes = await db.rawQuery('SELECT COUNT(*) as count FROM social_posts');
      final postCount = Sqflite.firstIntValue(postCountRes) ?? 0;

      if (postCount == 0) {
        final posts = [
          {
            'id': 'post_1',
            'user_id': 'user_arjun',
            'author_name': 'Arjun K.',
            'author_avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
            'type': 'photo',
            'caption': 'Sunrise blast through the Nandi Hills hairpins! Tarmac temperature was crisp and the front tire felt glued to every apex. 🏍️⚡',
            'media_url': 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=800',
            'thumbnail_url': '',
            'privacy': 'friends',
            'like_count': 38,
            'comment_count': 3,
            'share_count': 5,
            'save_count': 12,
            'status': 'active',
            'created_at': now.subtract(const Duration(hours: 4)).toIso8601String(),
            'updated_at': nowIso,
          },
          {
            'id': 'post_2',
            'user_id': 'user_priya',
            'author_name': 'Priya Nair',
            'author_avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
            'type': 'ride',
            'caption': 'Western Ghats monsoon loop completed! 240km of lush rainforest roads and dense mist. Maintained 99 safety score through the wet descents.',
            'media_url': 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=800',
            'thumbnail_url': '',
            'privacy': 'friends',
            'like_count': 52,
            'comment_count': 2,
            'share_count': 8,
            'save_count': 19,
            'status': 'active',
            'created_at': now.subtract(const Duration(hours: 9)).toIso8601String(),
            'updated_at': nowIso,
          },
          {
            'id': 'post_3',
            'user_id': 'user_rahul',
            'author_name': 'Rahul Sharma',
            'author_avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
            'type': 'photo',
            'caption': 'Upgraded the GT650 front brakes with Brembo sintered pads and braided steel lines. Braking fade is completely gone on downhill hairpins! 🏁🔧',
            'media_url': 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?w=800',
            'thumbnail_url': '',
            'privacy': 'friends',
            'like_count': 29,
            'comment_count': 1,
            'share_count': 3,
            'save_count': 7,
            'status': 'active',
            'created_at': now.subtract(const Duration(hours: 18)).toIso8601String(),
            'updated_at': nowIso,
          },
          {
            'id': 'post_4',
            'user_id': 'user_dhanush',
            'author_name': 'Dhanush Raj',
            'author_avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
            'type': 'photo',
            'caption': 'Testing gravel trail modes in the coffee estates of Coorg. The Boxer twin torque just pulls through everything effortlessly.',
            'media_url': 'https://images.unsplash.com/photo-1558980664-3a031cf67ea8?w=800',
            'thumbnail_url': '',
            'privacy': 'public',
            'like_count': 44,
            'comment_count': 2,
            'share_count': 6,
            'save_count': 14,
            'status': 'active',
            'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
            'updated_at': nowIso,
          },
          {
            'id': 'post_5',
            'user_id': 'user_ananya',
            'author_name': 'Ananya Sen',
            'author_avatar': 'https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400',
            'type': 'photo',
            'caption': 'Crossing Chang La pass at 17,590 ft. Cold air, high spirits, and zero mechanical issues on the Himalayan 450! 🏔️✨',
            'media_url': 'https://images.unsplash.com/photo-1609630875171-b1321377ee65?w=800',
            'thumbnail_url': '',
            'privacy': 'public',
            'like_count': 87,
            'comment_count': 4,
            'share_count': 15,
            'save_count': 33,
            'status': 'active',
            'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
            'updated_at': nowIso,
          },
        ];

        for (final p in posts) {
          await db.insert('social_posts', p, conflictAlgorithm: ConflictAlgorithm.ignore);
        }

        // Comments on Post 1
        final comments = [
          {
            'id': 'c_1_1',
            'post_id': 'post_1',
            'user_id': 'user_priya',
            'author_name': 'Priya Nair',
            'author_avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
            'text': 'What time did you reach? Traffic usually picks up by 6:30!',
            'created_at': now.subtract(const Duration(hours: 3, minutes: 40)).toIso8601String(),
            'updated_at': nowIso,
          },
          {
            'id': 'c_1_2',
            'post_id': 'post_1',
            'user_id': 'user_arjun',
            'author_name': 'Arjun K.',
            'author_avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
            'text': 'Hit the base at 5:15 AM! Empty roads all the way up.',
            'created_at': now.subtract(const Duration(hours: 3, minutes: 20)).toIso8601String(),
            'updated_at': nowIso,
          },
          {
            'id': 'c_1_3',
            'post_id': 'post_1',
            'user_id': 'user_rahul',
            'author_name': 'Rahul Sharma',
            'author_avatar': 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400',
            'text': 'Clean lines brother. Next week I am joining on the GT650.',
            'created_at': now.subtract(const Duration(hours: 2, minutes: 50)).toIso8601String(),
            'updated_at': nowIso,
          },
        ];

        for (final c in comments) {
          await db.insert('comments', c, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }

      // ── 4. Seed Stories / Moments ──────────────────────────────────────────
      final storyCountRes = await db.rawQuery('SELECT COUNT(*) as count FROM stories');
      final storyCount = Sqflite.firstIntValue(storyCountRes) ?? 0;

      if (storyCount == 0) {
        final stories = [
          {
            'id': 'story_arjun_1',
            'user_id': 'user_arjun',
            'author_name': 'Arjun K.',
            'author_avatar': 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=400',
            'media_url': 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=800',
            'caption': 'Dawn roll-out from Bangalore 🌅',
            'created_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
            'expires_at': now.add(const Duration(hours: 22)).toIso8601String(),
            'privacy': 'friends',
          },
          {
            'id': 'story_priya_1',
            'user_id': 'user_priya',
            'author_name': 'Priya Nair',
            'author_avatar': 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400',
            'media_url': 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=800',
            'caption': 'Chai break at 1400m elevation ☕',
            'created_at': now.subtract(const Duration(hours: 4)).toIso8601String(),
            'expires_at': now.add(const Duration(hours: 20)).toIso8601String(),
            'privacy': 'friends',
          },
          {
            'id': 'story_dhanush_1',
            'user_id': 'user_dhanush',
            'author_name': 'Dhanush Raj',
            'author_avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
            'media_url': 'https://images.unsplash.com/photo-1558980664-3a031cf67ea8?w=800',
            'caption': 'Trail scouting in progress 🌲',
            'created_at': now.subtract(const Duration(hours: 5)).toIso8601String(),
            'expires_at': now.add(const Duration(hours: 19)).toIso8601String(),
            'privacy': 'friends',
          },
        ];

        for (final s in stories) {
          await db.insert('stories', s, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }

      // ── 5. Seed Geotagged Ride Memories for Memory Map ──────────────────────
      // Seed memories for target user so they appear in both the Journal and Memory Map!
      final memCountRes = await db.rawQuery(
        'SELECT COUNT(*) as count FROM memories WHERE user_id = ?',
        [targetUserId],
      );
      final memCount = Sqflite.firstIntValue(memCountRes) ?? 0;

      if (memCount == 0) {
        final memories = [
          {
            'id': 'mem_nandi_peak',
            'user_id': targetUserId,
            'image_path': 'assets/images/onboard_telemetry.jpg',
            'thumbnail_path': 'assets/images/onboard_telemetry.jpg',
            'caption': 'Nandi Hills Peak Sunrise — Crisp morning air at 1,478m elevation. Front tire held every single corner.',
            'latitude': 13.3702,
            'longitude': 77.6835,
            'location_name': 'Nandi Hills Peak, Chikkaballapur',
            'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
            'updated_at': nowIso,
            'privacy': 'public',
            'ride_distance': 68.4,
            'ride_duration': 4500,
          },
          {
            'id': 'mem_charmadi_ghat',
            'user_id': targetUserId,
            'image_path': 'assets/images/onboard_squad.jpg',
            'thumbnail_path': 'assets/images/onboard_squad.jpg',
            'caption': 'Western Ghats Hairpin Run — 22 sweepers through dense rainforest mist and roaring waterfalls.',
            'latitude': 13.0642,
            'longitude': 75.4385,
            'location_name': 'Charmadi Ghat, Western Ghats',
            'created_at': now.subtract(const Duration(days: 5)).toIso8601String(),
            'updated_at': nowIso,
            'privacy': 'friends',
            'ride_distance': 154.2,
            'ride_duration': 9200,
          },
          {
            'id': 'mem_coastal_highway',
            'user_id': targetUserId,
            'image_path': 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=800',
            'thumbnail_path': 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=400',
            'caption': 'Maravanthe Coastal Blast — Arabian Sea on the left, Souparnika River on the right.',
            'latitude': 13.6931,
            'longitude': 74.6542,
            'location_name': 'Maravanthe Beach Road, Karnataka',
            'created_at': now.subtract(const Duration(days: 10)).toIso8601String(),
            'updated_at': nowIso,
            'privacy': 'public',
            'ride_distance': 92.0,
            'ride_duration': 5800,
          },
          {
            'id': 'mem_coorg_trails',
            'user_id': targetUserId,
            'image_path': 'assets/images/onboard_ai_coach.jpg',
            'thumbnail_path': 'assets/images/onboard_ai_coach.jpg',
            'caption': 'Coorg Coffee Country Trails — Standing on the pegs across damp plantation red soil.',
            'latitude': 12.4244,
            'longitude': 75.7382,
            'location_name': 'Madikeri Hill Roads, Coorg',
            'created_at': now.subtract(const Duration(days: 14)).toIso8601String(),
            'updated_at': nowIso,
            'privacy': 'friends',
            'ride_distance': 44.5,
            'ride_duration': 3400,
          },
          {
            'id': 'mem_bangalore_apex',
            'user_id': targetUserId,
            'image_path': 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=800',
            'thumbnail_path': 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=400',
            'caption': 'Apex Breakfast Rollout — Early 6 AM squadron roll with the crew through Cubbon Park.',
            'latitude': 12.9716,
            'longitude': 77.5946,
            'location_name': 'Cubbon Park Boulevard, Bangalore',
            'created_at': now.subtract(const Duration(days: 18)).toIso8601String(),
            'updated_at': nowIso,
            'privacy': 'public',
            'ride_distance': 38.0,
            'ride_duration': 2400,
          },
        ];

        for (final m in memories) {
          await db.insert('memories', m, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }

      // Also seed friend memories with location tags so Memory Map can show friend memories!
      final friendMemories = [
        {
          'id': 'mem_arjun_nandi',
          'user_id': 'user_arjun',
          'image_path': 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=800',
          'thumbnail_path': 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=400',
          'caption': 'Arjun K. — Corner carve on the Duke 390. Clean entry, smooth roll on throttle.',
          'latitude': 13.3820,
          'longitude': 77.6950,
          'location_name': 'Nandi Valley Curves',
          'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
          'updated_at': nowIso,
          'privacy': 'friends',
          'ride_distance': 55.0,
          'ride_duration': 3600,
        },
        {
          'id': 'mem_priya_charmadi',
          'user_id': 'user_priya',
          'image_path': 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=800',
          'thumbnail_path': 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=400',
          'caption': 'Priya Nair — Cloud bank hovering over the western ridge. Ninja 400 purring.',
          'latitude': 13.0850,
          'longitude': 75.4600,
          'location_name': 'Charmadi Viewpoint 3',
          'created_at': now.subtract(const Duration(days: 3)).toIso8601String(),
          'updated_at': nowIso,
          'privacy': 'friends',
          'ride_distance': 118.0,
          'ride_duration': 7200,
        },
      ];

      for (final fm in friendMemories) {
        await db.insert('memories', fm, conflictAlgorithm: ConflictAlgorithm.ignore);
      }

      // ── 6. Seed Squads & Group Rides ───────────────────────────────────────
      final squadCountRes = await db.rawQuery('SELECT COUNT(*) as count FROM squads');
      final squadCount = Sqflite.firstIntValue(squadCountRes) ?? 0;

      if (squadCount == 0) {
        final squads = [
          {
            'id': 'squad_apex',
            'creator_id': 'user_arjun',
            'name': 'Bangalore Apex Riders',
            'description': 'High-performance corner carving, track-day prep & early weekend morning runs.',
            'avatar_url': 'https://images.unsplash.com/photo-1558981403-c5f9899a28bc?w=400',
            'member_count': 18,
            'is_private': 0,
            'invite_code': 'RM-APEX',
            'created_at': now.subtract(const Duration(days: 60)).toIso8601String(),
            'updated_at': nowIso,
          },
          {
            'id': 'squad_ghats',
            'creator_id': 'user_priya',
            'name': 'Western Ghats Tourers',
            'description': 'Endurance touring, twisties mastery & scenic monsoon expeditions.',
            'avatar_url': 'https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?w=400',
            'member_count': 34,
            'is_private': 0,
            'invite_code': 'RM-GHAT',
            'created_at': now.subtract(const Duration(days: 90)).toIso8601String(),
            'updated_at': nowIso,
          },
        ];

        for (final s in squads) {
          await db.insert('squads', s, conflictAlgorithm: ConflictAlgorithm.ignore);
        }

        // Add Target User and Friends to Squads
        final squadMembers = [
          {'id': 'sm_1', 'squad_id': 'squad_apex', 'user_id': targetUserId, 'role': 'member', 'joined_at': nowIso},
          {'id': 'sm_2', 'squad_id': 'squad_apex', 'user_id': 'user_arjun', 'role': 'owner', 'joined_at': nowIso},
          {'id': 'sm_3', 'squad_id': 'squad_apex', 'user_id': 'user_rahul', 'role': 'member', 'joined_at': nowIso},
          {'id': 'sm_4', 'squad_id': 'squad_ghats', 'user_id': targetUserId, 'role': 'member', 'joined_at': nowIso},
          {'id': 'sm_5', 'squad_id': 'squad_ghats', 'user_id': 'user_priya', 'role': 'owner', 'joined_at': nowIso},
        ];

        for (final sm in squadMembers) {
          await db.insert('squad_members', sm, conflictAlgorithm: ConflictAlgorithm.ignore);
        }

        // Upcoming Group Ride
        final weekendSaturday = now.add(Duration(days: (6 - now.weekday) % 7 + 1));
        final groupRideTime = DateTime(weekendSaturday.year, weekendSaturday.month, weekendSaturday.day, 6, 0);

        final groupRides = [
          {
            'id': 'gr_nandi_sunrise',
            'squad_id': 'squad_apex',
            'creator_id': 'user_arjun',
            'title': 'Weekend Sunrise Run to Nandi Hills',
            'description': 'Staggered formation departure from Hebbal flyover at 6:00 AM sharp. Breakfast at Nandi foothills.',
            'start_time': groupRideTime.toIso8601String(),
            'start_location': 'Hebbal Flyover, Bangalore',
            'destination': 'Nandi Hills Summit, Karnataka',
            'status': 'upcoming',
            'privacy': 'squad',
            'created_at': nowIso,
          },
        ];

        for (final gr in groupRides) {
          await db.insert('group_rides', gr, conflictAlgorithm: ConflictAlgorithm.ignore);
        }

        final rideMembers = [
          {'id': 'grm_1', 'group_ride_id': 'gr_nandi_sunrise', 'user_id': 'user_arjun', 'status': 'joined', 'is_sharing_location': 1, 'last_latitude': 13.0358, 'last_longitude': 77.5970, 'last_updated': nowIso},
          {'id': 'grm_2', 'group_ride_id': 'gr_nandi_sunrise', 'user_id': targetUserId, 'status': 'joined', 'is_sharing_location': 1, 'last_latitude': 12.9716, 'last_longitude': 77.5946, 'last_updated': nowIso},
          {'id': 'grm_3', 'group_ride_id': 'gr_nandi_sunrise', 'user_id': 'user_rahul', 'status': 'joined', 'is_sharing_location': 0, 'last_latitude': 12.9800, 'last_longitude': 77.6000, 'last_updated': nowIso},
        ];

        for (final rm in rideMembers) {
          await db.insert('group_ride_members', rm, conflictAlgorithm: ConflictAlgorithm.ignore);
        }
      }
    } catch (_) {
      // Non-critical seeder exception suppressed to guarantee zero startup crash
    }
  }
}
