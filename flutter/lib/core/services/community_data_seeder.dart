import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'database_service.dart';

/// RiderMate 2.0 — Presentation Mode Data Seeder
/// Populates a comprehensive, realistic demo dataset so the presentation account
/// is fully stocked across all major screens:
/// 1. Dashboard (Greeting, stats, recent rides)
/// 2. Profile (Rithwik K R, Pro, RE Continental GT 650, 1,280 km, 24 rides, 1,240 XP)
/// 3. Friends (Arjun, Priya, Rahul, Karthik, Sai; Following: Aditya; Requests: Nikhil, Rohit; Suggested: Ananya)
/// 4. Group Rides (3 active/upcoming rides with squad members)
/// 5. Ride History (8 completed rides in Bangalore/Karnataka with route points)
/// 6. Safety Center & Score (Exact 87/100 score, 13-pt minor violation, safe trends)
/// 7. Safety Points & Gamification (1,240 XP, 5 unlocked achievements, active challenges)
/// 8. Garage & Vehicle (RE Continental GT 650, KA-01-EQ-4290, active insurance & PUC, 4 service records)
/// 9. Memories & Geotagged Map (5 personal + 2 friend memories with Bangalore/KA coordinates)
/// 10. Community Feed & Stories (6 rich posts with likes, comments, stories)
/// 11. Notifications (7 actionable in-app alerts across social, garage, safety, achievements)
class CommunityDataSeeder {
  static Future<void> seedAll({String? currentUserId}) async {
    try {
      final db = await DatabaseService.instance.database;
      final targetUserId = (currentUserId != null && currentUserId.isNotEmpty)
          ? currentUserId
          : 'default_user';

      // Discover all non-seeded rider user accounts so the active presentation user
      // on device automatically receives the complete presentation dataset.
      final allUserRows = await db.query('users', columns: ['id']);
      final Set<String> targetIdsSet = {
        targetUserId,
        'default_user',
        'user_guest',
        'user_rithwik',
      };
      if (currentUserId != null && currentUserId.isNotEmpty) {
        targetIdsSet.add(currentUserId);
      }
      for (final row in allUserRows) {
        final id = row['id'] as String;
        if (!id.startsWith('user_arjun') &&
            !id.startsWith('user_priya') &&
            !id.startsWith('user_rahul') &&
            !id.startsWith('user_karthik') &&
            !id.startsWith('user_sai') &&
            !id.startsWith('user_aditya') &&
            !id.startsWith('user_varun') &&
            !id.startsWith('user_nikhil') &&
            !id.startsWith('user_rohit') &&
            !id.startsWith('user_ananya')) {
          targetIdsSet.add(id);
        }
      }
      final targetIds = targetIdsSet.toList();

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
          'id': 'user_karthik',
          'username': 'karthik_mt09',
          'full_name': 'Karthik V.',
          'email': 'karthik@ridermate.app',
          'phone': '+919876543213',
          'photo_url': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
          'bio': 'Yamaha MT-09 🚀 | Triple cylinder torque junkie | Bengaluru, KA',
          'rider_level': 'Master',
          'xp': 7200,
          'distance_km': 7200.0,
          'total_rides': 98,
          'achievements': '["ach_speed_master", "ach_iron_butt"]',
          'preferences': '{"bike": "Yamaha MT-09"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 100)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_sai',
          'username': 'sai_interceptor',
          'full_name': 'Sai Prasad',
          'email': 'sai@ridermate.app',
          'phone': '+919876543214',
          'photo_url': 'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=400',
          'bio': 'Interceptor 650 ⚡ | Highway cruiser & twin-cylinder purist',
          'rider_level': 'Advanced',
          'xp': 3500,
          'distance_km': 3500.0,
          'total_rides': 52,
          'achievements': '["ach_weekend_warrior"]',
          'preferences': '{"bike": "RE Interceptor 650"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 70)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_aditya',
          'username': 'aditya_rr',
          'full_name': 'Aditya Rao',
          'email': 'aditya@ridermate.app',
          'phone': '+919876543215',
          'photo_url': 'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?w=400',
          'bio': 'BMW S1000RR 🏍️ | Superbike racer & track day coach | Bengaluru',
          'rider_level': 'Legend',
          'xp': 15800,
          'distance_km': 15800.0,
          'total_rides': 210,
          'achievements': '["ach_speed_master", "ach_track_king"]',
          'preferences': '{"bike": "BMW S1000RR"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 180)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_varun',
          'username': 'varun_adv',
          'full_name': 'Varun Gowda',
          'email': 'varun@ridermate.app',
          'phone': '+919876543216',
          'photo_url': 'https://images.unsplash.com/photo-1522075469751-3a6694fb2f61?w=400',
          'bio': 'KTM 390 Adventure 🏔️ | Offroad trail explorer & dirt tracker',
          'rider_level': 'Pro',
          'xp': 5600,
          'distance_km': 5600.0,
          'total_rides': 78,
          'achievements': '["ach_mountain_master"]',
          'preferences': '{"bike": "KTM 390 Adv"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 85)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_nikhil',
          'username': 'nikhil_speed400',
          'full_name': 'Nikhil M.',
          'email': 'nikhil@ridermate.app',
          'phone': '+919876543217',
          'photo_url': 'https://images.unsplash.com/photo-1492562080023-ab3db95bfbce?w=400',
          'bio': 'Triumph Speed 400 ⚡ | City commuter & weekend road-tripper',
          'rider_level': 'Intermediate',
          'xp': 2150,
          'distance_km': 2150.0,
          'total_rides': 38,
          'achievements': '["ach_first_ride"]',
          'preferences': '{"bike": "Triumph Speed 400"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 40)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_rohit',
          'username': 'rohit_cb350',
          'full_name': 'Rohit Kumar',
          'email': 'rohit@ridermate.app',
          'phone': '+919876543218',
          'photo_url': 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=400',
          'bio': 'Honda CB350RS 🏍️ | Retro modern thumper & highway cruiser',
          'rider_level': 'Intermediate',
          'xp': 1890,
          'distance_km': 1890.0,
          'total_rides': 32,
          'achievements': '["ach_first_ride"]',
          'preferences': '{"bike": "Honda CB350RS"}',
          'password_hash': 'seeded_demo_hash',
          'created_at': now.subtract(const Duration(days: 35)).toIso8601String(),
          'updated_at': nowIso,
        },
        {
          'id': 'user_ananya',
          'username': 'ananya_himalayan',
          'full_name': 'Ananya Sen',
          'email': 'ananya@ridermate.app',
          'phone': '+919876543219',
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
        await db.insert('users', rider, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // ── 2. Seed Presentation User Profile ────────────────────────────────
      for (final tId in targetIds) {
        // Do NOT overwrite real registered users (u-...)
        if (tId.startsWith('u-')) {
          continue;
        }

        final existing = await db.query('users', where: 'id = ?', whereArgs: [tId]);
        if (existing.isEmpty) {
          final uniqueUsername = tId == 'user_rithwik'
              ? 'rithwik_kr'
              : (tId == 'default_user' ? 'default_rider' : 'guest_rider_$tId');
          final existingName = 'Rithwik K R';
          final existingEmail = '$tId@ridermate.app';

          await db.insert(
            'users',
            {
              'id': tId,
              'username': uniqueUsername,
              'full_name': existingName,
              'email': existingEmail,
              'phone': '+919880012345',
              'photo_url': 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=400',
              'bio': 'Motorcycle enthusiast & canyon carver | Royal Enfield Continental GT 650 🏁 | Bengaluru, KA',
              'rider_level': 'Pro',
              'xp': 1240,
              'distance_km': 1280.5,
              'total_rides': 24,
              'achievements': '["ach_safe_rider", "ach_century", "ach_consistent_rider", "ach_weekend_explorer", "ach_first_ride"]',
              'preferences': '{"bike": "RE Continental GT 650"}',
              'password_hash': 'demo',
              'created_at': now.subtract(const Duration(days: 90)).toIso8601String(),
              'updated_at': nowIso,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }

        // Emergency contact for presentation accounts only if not already present
        final ecExisting = await db.query('emergency_contacts', where: 'user_id = ?', whereArgs: [tId]);
        if (ecExisting.isEmpty) {
          await db.insert(
            'emergency_contacts',
            {
              'id': 'ec_${tId}_1',
              'user_id': tId,
              'name': 'Kavya R.',
              'phone_number': '+919880098765',
              'relationship': 'Family',
              'is_primary': 1,
              'created_at': now.subtract(const Duration(days: 60)).toIso8601String(),
              'updated_at': nowIso,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
      }

      // ── 3. Seed Friends, Following, Requests ──────────────────────────────
      // Mutual friends: Arjun K., Priya Nair, Rahul Sharma, Karthik V., Sai Prasad, Varun Gowda
      final mutualFriends = [
        'user_arjun',
        'user_priya',
        'user_rahul',
        'user_karthik',
        'user_sai',
        'user_varun',
      ];

      for (final tId in targetIds) {
        for (final friendId in mutualFriends) {
          await db.insert(
            'friendships',
            {
              'id': 'fs_${tId}_$friendId',
              'user_id': tId,
              'friend_id': friendId,
              'status': 'accepted',
              'created_at': now.subtract(const Duration(days: 20)).toIso8601String(),
              'updated_at': nowIso,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          await db.insert(
            'friendships',
            {
              'id': 'fs_${friendId}_$tId',
              'user_id': friendId,
              'friend_id': tId,
              'status': 'accepted',
              'created_at': now.subtract(const Duration(days: 20)).toIso8601String(),
              'updated_at': nowIso,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }

        // Outgoing following: Aditya Rao (only user -> Aditya, so status = following)
        await db.insert(
          'friendships',
          {
            'id': 'fs_${tId}_user_aditya',
            'user_id': tId,
            'friend_id': 'user_aditya',
            'status': 'accepted',
            'created_at': now.subtract(const Duration(days: 10)).toIso8601String(),
            'updated_at': nowIso,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        // Incoming Friend Request from Nikhil M. (ready to accept)
        await db.insert(
          'friend_requests',
          {
            'id': 'freq_nikhil_$tId',
            'sender_id': 'user_nikhil',
            'receiver_id': tId,
            'status': 'pending',
            'created_at': now.subtract(const Duration(hours: 3)).toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        // Outgoing Friend Request from user to Rohit Kumar (in Sent tab)
        await db.insert(
          'friend_requests',
          {
            'id': 'freq_${tId}_rohit',
            'sender_id': tId,
            'receiver_id': 'user_rohit',
            'status': 'pending',
            'created_at': now.subtract(const Duration(hours: 6)).toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      // ── 4. Seed Garage & Vehicle ───────────────────────────────────────────
      for (final tId in targetIds) {
        final vehicleId = 'veh_${tId}_gt650';
        await db.insert(
          'vehicles',
          {
            'id': vehicleId,
            'user_id': tId,
            'brand': 'Royal Enfield',
            'model': 'Continental GT 650',
            'variant': 'Mr Clean Chrome',
            'year': 2024,
            'registration_number': 'KA-01-EQ-4290',
            'fuel_type': 'Petrol',
            'engine_cc': 648,
            'color': 'Chrome / British Racing Green',
            'odometer_km': 4820.0,
            'purchase_date': now.subtract(const Duration(days: 240)).toIso8601String(),
            'insurance_expiry': now.add(const Duration(days: 142)).toIso8601String(),
            'puc_expiry': now.add(const Duration(days: 95)).toIso8601String(),
            'last_service_date': now.subtract(const Duration(days: 45)).toIso8601String(),
            'next_service_date': now.add(const Duration(days: 135)).toIso8601String(),
            'last_service_odometer': 3500.0,
            'service_interval_km': 5000.0,
            'service_interval_days': 180,
            'is_default': 1,
            'is_primary': 1,
            'documents_json': jsonEncode([
              {'type': 'RC', 'number': 'KA01EQ4290', 'status': 'verified'},
              {'type': 'Insurance', 'policy': 'ICICI-LOMBARD-882194', 'expiry': '2027-02-15'}
            ]),
            'notes': 'Equipped with Brembo sintered brake pads, Motul 7100 10W-50 fully synthetic oil, and AEW custom megaphone slip-ons.',
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        // Maintenance records
        final services = [
          {
            'id': 'maint_${tId}_1',
            'vehicle_id': vehicleId,
            'user_id': tId,
            'service_type': 'First Service & Inspection',
            'date': now.subtract(const Duration(days: 210)).toIso8601String(),
            'odometer': 500.0,
            'cost': 2450.0,
            'workshop': 'Royal Enfield Flagship Store, BTM Layout',
            'notes': 'Motul 7100 engine oil change, valve clearance check, tappet adjustment, and chain tensioning.',
            'parts_replaced_json': jsonEncode(['Engine Oil (Motul 7100)', 'Oil Filter', 'Crush Washer']),
            'created_at': now.subtract(const Duration(days: 210)).toIso8601String(),
          },
          {
            'id': 'maint_${tId}_2',
            'vehicle_id': vehicleId,
            'user_id': tId,
            'service_type': 'Periodic Maintenance Service',
            'date': now.subtract(const Duration(days: 120)).toIso8601String(),
            'odometer': 3500.0,
            'cost': 3850.0,
            'workshop': 'Royal Enfield Service Hub, Koramangala',
            'notes': '3500 km routine check, spark plug inspection, throttle body cleaning, air filter replacement.',
            'parts_replaced_json': jsonEncode(['Engine Oil (3.1L)', 'Air Filter Element', 'Sprocket Carrier Bushing']),
            'created_at': now.subtract(const Duration(days: 120)).toIso8601String(),
          },
          {
            'id': 'maint_${tId}_3',
            'vehicle_id': vehicleId,
            'user_id': tId,
            'service_type': 'Brembo Brake Upgrade & Fluid Flush',
            'date': now.subtract(const Duration(days: 60)).toIso8601String(),
            'odometer': 4200.0,
            'cost': 4200.0,
            'workshop': 'Apex Moto Performance, Indiranagar',
            'notes': 'Installed Brembo sintered front pads. Brake fluid flushed with DOT 4 racing fluid. Zero fade on Nandi descents.',
            'parts_replaced_json': jsonEncode(['Brembo Sintered Brake Pads', 'Brembo DOT4 Racing Fluid']),
            'created_at': now.subtract(const Duration(days: 60)).toIso8601String(),
          },
          {
            'id': 'maint_${tId}_4',
            'vehicle_id': vehicleId,
            'user_id': tId,
            'service_type': 'Chain Deep Clean & Lubrication',
            'date': now.subtract(const Duration(days: 14)).toIso8601String(),
            'odometer': 4750.0,
            'cost': 650.0,
            'workshop': 'Self / Home Garage',
            'notes': 'Rolon O-ring chain degreased thoroughly with kerosene, dried, and treated with Motul Factory Line chain lube. Slack adjusted to 25mm.',
            'parts_replaced_json': jsonEncode(['Motul C2 Chain Lube']),
            'created_at': now.subtract(const Duration(days: 14)).toIso8601String(),
          },
        ];

        for (final s in services) {
          await db.insert('maintenance_records', s, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }

      // ── 5. Seed Safety Score, Violations & Gamification ─────────────────────
      for (final tId in targetIds) {
        // Minor telemetry deviation (13 points penalty) -> 100 - 13 = exact 87/100 safety score!
        await db.insert(
          'traffic_violations',
          {
            'id': 'tv_${tId}_1',
            'user_id': tId,
            'ride_id': 'ride_blr_1',
            'vehicle_id': 'veh_${tId}_gt650',
            'type': 'speed_deviation',
            'severity': 'medium',
            'points': 13,
            'timestamp': now.subtract(const Duration(days: 8)).toIso8601String(),
            'latitude': 13.1250,
            'longitude': 77.6200,
            'speed': 88.0,
            'speed_limit': 80.0,
            'confidence': 0.95,
            'source': 'telemetry',
            'evidence': 'Brief speed deviation on open highway sector (88 km/h in 80 zone). Quickly returned to cruising speed.',
            'status': 'active',
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        // Seed 5 Unlocked Achievements (Total XP: 1,240)
        final userAchievements = [
          {
            'id': 'ach_${tId}_safe',
            'user_id': tId,
            'type': 'safety',
            'title': 'Safe Rider',
            'description': 'Completed 10 consecutive rides with zero high-G deceleration alerts',
            'xp_reward': 200,
            'icon': 'verified_user',
            'unlocked_at': now.subtract(const Duration(days: 10)).toIso8601String(),
          },
          {
            'id': 'ach_${tId}_century',
            'user_id': tId,
            'type': 'distance',
            'title': 'Century Club',
            'description': 'Logged a single ride exceeding 100 km distance',
            'xp_reward': 350,
            'icon': 'workspace_premium',
            'unlocked_at': now.subtract(const Duration(days: 20)).toIso8601String(),
          },
          {
            'id': 'ach_${tId}_consistent',
            'user_id': tId,
            'type': 'habit',
            'title': 'Consistent Pilot',
            'description': 'Completed 5 weekend rides within a single calendar month',
            'xp_reward': 250,
            'icon': 'repeat',
            'unlocked_at': now.subtract(const Duration(days: 15)).toIso8601String(),
          },
          {
            'id': 'ach_${tId}_explorer',
            'user_id': tId,
            'type': 'exploration',
            'title': 'Western Ghats Scout',
            'description': 'Explored 3 distinct mountain routes across Karnataka',
            'xp_reward': 300,
            'icon': 'terrain',
            'unlocked_at': now.subtract(const Duration(days: 5)).toIso8601String(),
          },
          {
            'id': 'ach_${tId}_first',
            'user_id': tId,
            'type': 'milestone',
            'title': 'Ignition',
            'description': 'First ride recorded on the RiderMate telemetry engine',
            'xp_reward': 140,
            'icon': 'flag',
            'unlocked_at': now.subtract(const Duration(days: 60)).toIso8601String(),
          },
        ];

        for (final a in userAchievements) {
          await db.insert('achievements', a, conflictAlgorithm: ConflictAlgorithm.replace);
        }

        // Active Challenges
        final challenges = [
          {
            'id': 'chal_weekly_distance',
            'title': 'Ride 100 km This Week',
            'description': 'Log 100 km of safe rides during the current week',
            'type': 'distance',
            'target_value': 100.0,
            'xp_reward': 150,
            'start_date': now.subtract(const Duration(days: 3)).toIso8601String(),
            'end_date': now.add(const Duration(days: 4)).toIso8601String(),
            'is_active': 1,
          },
          {
            'id': 'chal_safe_streak',
            'title': 'Complete 5 Safe Rides (>85 Score)',
            'description': 'Maintain smooth throttle control and stay within posted limits',
            'type': 'safety',
            'target_value': 5.0,
            'xp_reward': 200,
            'start_date': now.subtract(const Duration(days: 5)).toIso8601String(),
            'end_date': now.add(const Duration(days: 2)).toIso8601String(),
            'is_active': 1,
          },
          {
            'id': 'chal_dawn_run',
            'title': 'Dawn Patrol Explorer',
            'description': 'Start a ride before 6:30 AM to beat city traffic',
            'type': 'habit',
            'target_value': 1.0,
            'xp_reward': 100,
            'start_date': now.subtract(const Duration(days: 7)).toIso8601String(),
            'end_date': now.add(const Duration(days: 7)).toIso8601String(),
            'is_active': 1,
          },
        ];

        for (final c in challenges) {
          await db.insert('challenges', c, conflictAlgorithm: ConflictAlgorithm.replace);
        }

        // User challenge progress
        await db.insert(
          'user_challenges',
          {
            'id': '${tId}_chal_weekly_distance',
            'user_id': tId,
            'challenge_id': 'chal_weekly_distance',
            'progress': 72.0,
            'status': 'active',
            'started_at': now.subtract(const Duration(days: 3)).toIso8601String(),
            'completed_at': null,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        await db.insert(
          'user_challenges',
          {
            'id': '${tId}_chal_safe_streak',
            'user_id': tId,
            'challenge_id': 'chal_safe_streak',
            'progress': 4.0,
            'status': 'active',
            'started_at': now.subtract(const Duration(days: 5)).toIso8601String(),
            'completed_at': null,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );

        await db.insert(
          'user_challenges',
          {
            'id': '${tId}_chal_dawn_run',
            'user_id': tId,
            'challenge_id': 'chal_dawn_run',
            'progress': 1.0,
            'status': 'completed',
            'started_at': now.subtract(const Duration(days: 7)).toIso8601String(),
            'completed_at': now.subtract(const Duration(days: 2)).toIso8601String(),
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      // ── 6. Seed Ride History (rides & ride_points) ──────────────────────────
      final sampleRides = [
        {
          'id': 'ride_blr_1',
          'title': 'Nandi Hills Dawn Apex',
          'distance': 62.4,
          'duration': 5280, // 1h 28m
          'avgSpeed': 42.5,
          'maxSpeed': 88.0,
          'elevation': 540.0,
          'calories': 920,
          'score': 92,
          'weather': 'Clear, 22°C',
          'origin': 'Hebbal, Bangalore',
          'destination': 'Nandi Hills Peak, Karnataka',
          'daysAgo': 1,
          'coords': [
            [13.0358, 77.5970],
            [13.1986, 77.7066],
            [13.3702, 77.6835],
          ],
        },
        {
          'id': 'ride_blr_2',
          'title': 'Kanakapura Country Run',
          'distance': 54.0,
          'duration': 4500, // 1h 15m
          'avgSpeed': 43.2,
          'maxSpeed': 82.0,
          'elevation': 210.0,
          'calories': 780,
          'score': 88,
          'weather': 'Sunny, 24°C',
          'origin': 'Banashankari, Bangalore',
          'destination': 'Kanakapura Town, Karnataka',
          'daysAgo': 3,
          'coords': [
            [12.9250, 77.5460],
            [12.7500, 77.5000],
            [12.5450, 77.4200],
          ],
        },
        {
          'id': 'ride_blr_3',
          'title': 'Electronic City Expressway Run',
          'distance': 28.5,
          'duration': 2280, // 38m
          'avgSpeed': 45.0,
          'maxSpeed': 78.0,
          'elevation': 65.0,
          'calories': 420,
          'score': 95,
          'weather': 'Clear, 23°C',
          'origin': 'Koramangala, Bangalore',
          'destination': 'Electronic City Phase 1',
          'daysAgo': 5,
          'coords': [
            [12.9352, 77.6245],
            [12.8900, 77.6500],
            [12.8452, 77.6602],
          ],
        },
        {
          'id': 'ride_blr_4',
          'title': 'Ramanagara Hill Sweepers',
          'distance': 48.2,
          'duration': 4080, // 1h 08m
          'avgSpeed': 42.5,
          'maxSpeed': 85.0,
          'elevation': 320.0,
          'calories': 710,
          'score': 86,
          'weather': 'Partly Cloudy, 25°C',
          'origin': 'Kengeri, Bangalore',
          'destination': 'Ramanagara Rocks, Karnataka',
          'daysAgo': 8,
          'coords': [
            [12.9100, 77.4800],
            [12.8200, 77.3800],
            [12.7200, 77.2800],
          ],
        },
        {
          'id': 'ride_blr_5',
          'title': 'Bengaluru-Mysuru Heritage Highway',
          'distance': 145.0,
          'duration': 11400, // 3h 10m
          'avgSpeed': 45.8,
          'maxSpeed': 94.0,
          'elevation': 410.0,
          'calories': 1850,
          'score': 84,
          'weather': 'Sunny, 28°C',
          'origin': 'Bengaluru City',
          'destination': 'Mysuru Palace, Karnataka',
          'daysAgo': 12,
          'coords': [
            [12.9716, 77.5946],
            [12.7200, 77.2800],
            [12.5200, 76.9000],
            [12.3052, 76.6552],
          ],
        },
        {
          'id': 'ride_blr_6',
          'title': 'Bannerghatta Forest Fringe',
          'distance': 34.2,
          'duration': 2880, // 48m
          'avgSpeed': 42.8,
          'maxSpeed': 72.0,
          'elevation': 145.0,
          'calories': 480,
          'score': 91,
          'weather': 'Pleasant, 22°C',
          'origin': 'JP Nagar, Bangalore',
          'destination': 'Bannerghatta Safari Edge',
          'daysAgo': 16,
          'coords': [
            [12.9063, 77.5857],
            [12.8500, 77.5900],
            [12.8009, 77.5777],
          ],
        },
        {
          'id': 'ride_blr_7',
          'title': 'Anekal to Hosur Border Sweep',
          'distance': 32.8,
          'duration': 2700, // 45m
          'avgSpeed': 43.7,
          'maxSpeed': 76.0,
          'elevation': 110.0,
          'calories': 450,
          'score': 89,
          'weather': 'Morning Mist, 21°C',
          'origin': 'Anekal, Karnataka',
          'destination': 'Hosur Outer Ring',
          'daysAgo': 20,
          'coords': [
            [12.7108, 77.6967],
            [12.7300, 77.7600],
            [12.7409, 77.8253],
          ],
        },
        {
          'id': 'ride_blr_8',
          'title': 'Bengaluru South Ring Circuit',
          'distance': 76.5,
          'duration': 6120, // 1h 42m
          'avgSpeed': 45.0,
          'maxSpeed': 86.0,
          'elevation': 230.0,
          'calories': 1040,
          'score': 87,
          'weather': 'Clear, 24°C',
          'origin': 'Hebbal, Bangalore',
          'destination': 'Silk Board, Bangalore',
          'daysAgo': 25,
          'coords': [
            [13.0358, 77.5970],
            [12.9716, 77.5946],
            [12.9172, 77.6228],
          ],
        },
      ];

      for (final r in sampleRides) {
        final daysAgo = r['daysAgo'] as int;
        final rideTime = now.subtract(Duration(days: daysAgo, hours: 2));
        final endTime = rideTime.add(Duration(seconds: r['duration'] as int));

        for (final tId in targetIds) {
          final rideId = '${r['id']}_$tId';
          await db.insert(
            'rides',
            {
              'id': rideId,
              'title': r['title'] as String,
              'vehicle': 'Royal Enfield Continental GT 650',
              'start_time': rideTime.millisecondsSinceEpoch,
              'end_time': endTime.millisecondsSinceEpoch,
              'duration_seconds': r['duration'] as int,
              'distance_km': (r['distance'] as num).toDouble(),
              'average_speed': (r['avgSpeed'] as num).toDouble(),
              'max_speed': (r['maxSpeed'] as num).toDouble(),
              'elevation': (r['elevation'] as num).toDouble(),
              'calories': r['calories'] as int,
              'weather': r['weather'] as String,
              'ride_score': r['score'] as int,
              'status': 'completed',
              'ride_mode': 'solo',
              'user_id': tId,
              'origin': r['origin'] as String,
              'destination': r['destination'] as String,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          // Route points
          final coords = r['coords'] as List<List<double>>;
          for (var i = 0; i < coords.length; i++) {
            await db.insert(
              'ride_points',
              {
                'ride_id': rideId,
                'point_index': i,
                'latitude': coords[i][0],
                'longitude': coords[i][1],
                'speed': (r['avgSpeed'] as num).toDouble(),
                'timestamp': rideTime.millisecondsSinceEpoch + (i * 60000),
                'elevation': (r['elevation'] as num).toDouble() / (i + 1),
                'heading': 45.0,
                'accuracy': 3.0,
              },
              conflictAlgorithm: ConflictAlgorithm.replace,
            );
          }
        }
      }

      // ── 7. Seed In-App Notifications ───────────────────────────────────────
      for (final tId in targetIds) {
        final notifs = [
          {
            'id': 'notif_${tId}_1',
            'user_id': tId,
            'type': 'social',
            'title': 'Arjun K. accepted your friend request',
            'body': 'You are now connected with Arjun K. Check out his recent Nandi Hills sunrise run!',
            'created_at': now.subtract(const Duration(hours: 2)).toIso8601String(),
            'read_at': null,
            'route': '/community',
            'entity_id': 'user_arjun',
            'priority': 'normal',
          },
          {
            'id': 'notif_${tId}_2',
            'user_id': tId,
            'type': 'social',
            'title': 'Squad Ride Invitation',
            'body': "Arjun K. invited you to 'Weekend Sunrise Run to Nandi Hills' this Saturday at 6:00 AM.",
            'created_at': now.subtract(const Duration(hours: 5)).toIso8601String(),
            'read_at': null,
            'route': '/community',
            'entity_id': 'gr_nandi_sunrise',
            'priority': 'high',
          },
          {
            'id': 'notif_${tId}_3',
            'user_id': tId,
            'type': 'maintenance',
            'title': 'Chain Lubrication Recommended',
            'body': 'Your Continental GT 650 has logged 450 km since last chain service. Recommended to inspect & lube.',
            'created_at': now.subtract(const Duration(days: 1)).toIso8601String(),
            'read_at': null,
            'route': '/garage',
            'entity_id': 'veh_${tId}_gt650',
            'priority': 'normal',
          },
          {
            'id': 'notif_${tId}_4',
            'user_id': tId,
            'type': 'safety',
            'title': 'Weekly Safety Rating: 87/100',
            'body': 'Great discipline on the throttle! Your average cornering smoothness improved by 14% this week.',
            'created_at': now.subtract(const Duration(days: 2)).toIso8601String(),
            'read_at': now.subtract(const Duration(days: 1)).toIso8601String(),
            'route': '/safety',
            'entity_id': 'safety_weekly',
            'priority': 'normal',
          },
          {
            'id': 'notif_${tId}_5',
            'user_id': tId,
            'type': 'achievement',
            'title': 'Achievement Unlocked: Western Ghats Scout!',
            'body': 'You earned 300 XP for completing rides across Charmadi and Coorg passes.',
            'created_at': now.subtract(const Duration(days: 5)).toIso8601String(),
            'read_at': now.subtract(const Duration(days: 4)).toIso8601String(),
            'route': '/achievements',
            'entity_id': 'ach_${tId}_explorer',
            'priority': 'high',
          },
          {
            'id': 'notif_${tId}_6',
            'user_id': tId,
            'type': 'maintenance',
            'title': 'Insurance Policy Active',
            'body': 'Comprehensive policy for KA-01-EQ-4290 is active with 142 days remaining.',
            'created_at': now.subtract(const Duration(days: 7)).toIso8601String(),
            'read_at': now.subtract(const Duration(days: 6)).toIso8601String(),
            'route': '/garage',
            'entity_id': 'veh_${tId}_gt650',
            'priority': 'low',
          },
          {
            'id': 'notif_${tId}_7',
            'user_id': tId,
            'type': 'ride',
            'title': 'Ride Telemetry Synced',
            'body': 'Bengaluru-Mysuru Heritage Highway (145.0 km) processed with 84 safety score and 1,850 kcal.',
            'created_at': now.subtract(const Duration(days: 12)).toIso8601String(),
            'read_at': now.subtract(const Duration(days: 12)).toIso8601String(),
            'route': '/rideHistory',
            'entity_id': 'ride_blr_5',
            'priority': 'low',
          },
        ];

        for (final n in notifs) {
          await db.insert('notifications', n, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }

      // ── 8. Seed Social Feed Posts, Comments, and Likes ─────────────────────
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
          'user_id': 'user_karthik',
          'author_name': 'Karthik V.',
          'author_avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
          'type': 'photo',
          'caption': 'Quick dawn throttle therapy on the MT-09. Quickshifter autoblips singing across the NICE road flyovers at 6 AM. 🚀',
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
        await db.insert('social_posts', p, conflictAlgorithm: ConflictAlgorithm.replace);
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
        await db.insert('comments', c, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // ── 9. Seed Stories ────────────────────────────────────────────────────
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
          'id': 'story_karthik_1',
          'user_id': 'user_karthik',
          'author_name': 'Karthik V.',
          'author_avatar': 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400',
          'media_url': 'https://images.unsplash.com/photo-1558980664-3a031cf67ea8?w=800',
          'caption': 'Quick fuel top-up before NICE Road ⛽',
          'created_at': now.subtract(const Duration(hours: 5)).toIso8601String(),
          'expires_at': now.add(const Duration(hours: 19)).toIso8601String(),
          'privacy': 'friends',
        },
      ];

      for (final s in stories) {
        await db.insert('stories', s, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // ── 10. Seed Geotagged Ride Memories ───────────────────────────────────
      for (final tId in targetIds) {
        final memories = [
          {
            'id': 'mem_nandi_peak_$tId',
            'user_id': tId,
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
            'id': 'mem_charmadi_ghat_$tId',
            'user_id': tId,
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
            'id': 'mem_coastal_highway_$tId',
            'user_id': tId,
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
            'id': 'mem_coorg_trails_$tId',
            'user_id': tId,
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
            'id': 'mem_bangalore_apex_$tId',
            'user_id': tId,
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
          await db.insert('memories', m, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }

      // Friend memories with locations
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
        await db.insert('memories', fm, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // ── 11. Seed Squads & Group Rides ──────────────────────────────────────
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
        await db.insert('squads', s, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // Squad memberships
      for (final tId in targetIds) {
        final squadMembers = [
          {'id': 'sm_${tId}_apex', 'squad_id': 'squad_apex', 'user_id': tId, 'role': 'member', 'joined_at': nowIso},
          {'id': 'sm_arjun_apex', 'squad_id': 'squad_apex', 'user_id': 'user_arjun', 'role': 'owner', 'joined_at': nowIso},
          {'id': 'sm_rahul_apex', 'squad_id': 'squad_apex', 'user_id': 'user_rahul', 'role': 'member', 'joined_at': nowIso},
          {'id': 'sm_karthik_apex', 'squad_id': 'squad_apex', 'user_id': 'user_karthik', 'role': 'member', 'joined_at': nowIso},
          {'id': 'sm_${tId}_ghats', 'squad_id': 'squad_ghats', 'user_id': tId, 'role': 'member', 'joined_at': nowIso},
          {'id': 'sm_priya_ghats', 'squad_id': 'squad_ghats', 'user_id': 'user_priya', 'role': 'owner', 'joined_at': nowIso},
        ];

        for (final sm in squadMembers) {
          await db.insert('squad_members', sm, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }

      // 3 Seeded Group Rides
      final weekendSaturday = now.add(Duration(days: (6 - now.weekday) % 7 + 1));
      final groupRideTime1 = DateTime(weekendSaturday.year, weekendSaturday.month, weekendSaturday.day, 6, 0);
      final groupRideTime2 = DateTime(weekendSaturday.year, weekendSaturday.month, weekendSaturday.day + 1, 6, 30);
      final groupRideTime3 = DateTime(weekendSaturday.year, weekendSaturday.month, weekendSaturday.day + 7, 7, 0);

      final groupRides = [
        {
          'id': 'gr_nandi_sunrise',
          'squad_id': 'squad_apex',
          'creator_id': 'user_arjun',
          'title': 'Weekend Sunrise Run to Nandi Hills',
          'description': 'Staggered formation departure from Hebbal flyover at 6:00 AM sharp. Breakfast at Nandi foothills.',
          'start_time': groupRideTime1.toIso8601String(),
          'start_location': 'Hebbal Flyover, Bangalore',
          'destination': 'Nandi Hills Summit, Karnataka',
          'status': 'upcoming',
          'privacy': 'squad',
          'created_at': nowIso,
        },
        {
          'id': 'gr_bengaluru_loop',
          'squad_id': 'squad_apex',
          'creator_id': targetUserId,
          'title': 'Weekend Bengaluru Southern Ridge Loop',
          'description': 'Kanakapura road twisties to Harohalli lake, returning via Bannerghatta forest fringe.',
          'start_time': groupRideTime2.toIso8601String(),
          'start_location': 'NICE Road Kanakapura Toll, Bengaluru',
          'destination': 'Harohalli Lake, Karnataka',
          'status': 'upcoming',
          'privacy': 'squad',
          'created_at': nowIso,
        },
        {
          'id': 'gr_breakfast_run',
          'squad_id': 'squad_ghats',
          'creator_id': targetUserId,
          'title': 'Morning Coffee & Masala Dosa Run',
          'description': 'Relaxed cruising pace down Old Madras Road for woodfire dosas at Mulbagal.',
          'start_time': groupRideTime3.toIso8601String(),
          'start_location': 'KR Puram Bridge, Bengaluru',
          'destination': 'Mulbagal Dosa Point, Karnataka',
          'status': 'upcoming',
          'privacy': 'squad',
          'created_at': nowIso,
        },
      ];

      for (final gr in groupRides) {
        await db.insert('group_rides', gr, conflictAlgorithm: ConflictAlgorithm.replace);
      }

      // Group ride members
      for (final tId in targetIds) {
        final rideMembers = [
          {'id': 'grm_1_$tId', 'group_ride_id': 'gr_nandi_sunrise', 'user_id': 'user_arjun', 'status': 'joined', 'is_sharing_location': 1, 'last_latitude': 13.0358, 'last_longitude': 77.5970, 'last_updated': nowIso},
          {'id': 'grm_2_$tId', 'group_ride_id': 'gr_nandi_sunrise', 'user_id': tId, 'status': 'joined', 'is_sharing_location': 1, 'last_latitude': 12.9716, 'last_longitude': 77.5946, 'last_updated': nowIso},
          {'id': 'grm_3_$tId', 'group_ride_id': 'gr_nandi_sunrise', 'user_id': 'user_rahul', 'status': 'joined', 'is_sharing_location': 0, 'last_latitude': 12.9800, 'last_longitude': 77.6000, 'last_updated': nowIso},
          {'id': 'grm_4_$tId', 'group_ride_id': 'gr_nandi_sunrise', 'user_id': 'user_karthik', 'status': 'joined', 'is_sharing_location': 1, 'last_latitude': 13.0100, 'last_longitude': 77.5800, 'last_updated': nowIso},
          {'id': 'grm_5_$tId', 'group_ride_id': 'gr_nandi_sunrise', 'user_id': 'user_sai', 'status': 'joined', 'is_sharing_location': 0, 'last_latitude': 12.9300, 'last_longitude': 77.6100, 'last_updated': nowIso},
          {'id': 'grm_6_$tId', 'group_ride_id': 'gr_bengaluru_loop', 'user_id': tId, 'status': 'joined', 'is_sharing_location': 1, 'last_latitude': 12.9716, 'last_longitude': 77.5946, 'last_updated': nowIso},
          {'id': 'grm_7_$tId', 'group_ride_id': 'gr_bengaluru_loop', 'user_id': 'user_aditya', 'status': 'joined', 'is_sharing_location': 1, 'last_latitude': 12.9350, 'last_longitude': 77.5350, 'last_updated': nowIso},
          {'id': 'grm_8_$tId', 'group_ride_id': 'gr_bengaluru_loop', 'user_id': 'user_varun', 'status': 'joined', 'is_sharing_location': 0, 'last_latitude': 12.9100, 'last_longitude': 77.5000, 'last_updated': nowIso},
          {'id': 'grm_9_$tId', 'group_ride_id': 'gr_breakfast_run', 'user_id': tId, 'status': 'joined', 'is_sharing_location': 1, 'last_latitude': 12.9716, 'last_longitude': 77.5946, 'last_updated': nowIso},
          {'id': 'grm_10_$tId', 'group_ride_id': 'gr_breakfast_run', 'user_id': 'user_nikhil', 'status': 'joined', 'is_sharing_location': 0, 'last_latitude': 13.0000, 'last_longitude': 77.6900, 'last_updated': nowIso},
        ];

        for (final rm in rideMembers) {
          await db.insert('group_ride_members', rm, conflictAlgorithm: ConflictAlgorithm.replace);
        }
      }
    } catch (_) {
      // Non-critical seeder exception suppressed to guarantee zero startup crash
    }
  }
}
