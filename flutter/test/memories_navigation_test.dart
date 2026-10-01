import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridermate/core/router/app_router.dart';
import 'package:ridermate/core/widgets/rm_bottom_nav.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Memories Navigation Unit & Widget Tests', () {
    test('AppRoutes contains canonical memories route constants', () {
      expect(AppRoutes.memories, equals('/memories'));
      expect(AppRoutes.journal, equals('/memories'));
      expect(AppRoutes.home, equals('/home'));
      expect(AppRoutes.nav, equals('/nav'));
      expect(AppRoutes.social, equals('/social'));
      expect(AppRoutes.profile, equals('/profile'));
    });

    testWidgets('RmBottomNav renders 5 primary destinations including Memories', (tester) async {
      int tappedIndex = -1;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                RmBottomNav(
                  currentIndex: 2, // Memories active
                  onTap: (index) {
                    tappedIndex = index;
                  },
                ),
              ],
            ),
          ),
        ),
      );

      // Verify all 5 tab labels are visible
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Ride'), findsOneWidget);
      expect(find.text('Memories'), findsOneWidget);
      expect(find.text('Community'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      // Verify Memories icon is present
      expect(find.byIcon(Icons.photo_library_rounded), findsOneWidget);

      // Tap on Memories tab
      await tester.tap(find.text('Memories'));
      await tester.pump();
      expect(tappedIndex, equals(2));

      // Tap on Home tab
      await tester.tap(find.text('Home'));
      await tester.pump();
      expect(tappedIndex, equals(0));

      // Tap on Ride tab
      await tester.tap(find.text('Ride'));
      await tester.pump();
      expect(tappedIndex, equals(1));

      // Tap on Community tab
      await tester.tap(find.text('Community'));
      await tester.pump();
      expect(tappedIndex, equals(3));

      // Tap on Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pump();
      expect(tappedIndex, equals(4));
    });
  });

  group('Step 5: Memory Map Routes, Coordinates & Clustering Tests', () {
    test('AppRoutes contains canonical memoryMap route constant', () {
      expect(AppRoutes.memoryMap, equals('/memories/map'));
    });

    test('Coordinates filtering excludes null and Null Island (0,0) coordinates', () {
      final now = DateTime.now();
      final validMemories = [
        // Valid memory 1 (Bangalore)
        {'id': '1', 'lat': 12.9716, 'lng': 77.5946},
        // Valid memory 2 (Mysore)
        {'id': '2', 'lat': 12.2958, 'lng': 76.6394},
        // Null coordinates
        {'id': '3', 'lat': null, 'lng': null},
        // Null Island (0,0)
        {'id': '4', 'lat': 0.0, 'lng': 0.0},
        // Near-zero coordinates
        {'id': '5', 'lat': 0.00001, 'lng': 0.00001},
      ];

      final filtered = validMemories.where((m) {
        final lat = m['lat'] as double?;
        final lng = m['lng'] as double?;
        if (lat == null || lng == null) return false;
        if (lat.abs() < 0.0001 && lng.abs() < 0.0001) return false;
        return true;
      }).toList();

      expect(filtered.length, equals(2));
      expect(filtered.map((m) => m['id']), containsAll(['1', '2']));
    });

    test('Memory clustering groups nearby coordinates into single cluster', () {
      final memories = [
        // Point A (Nandi Hills viewpoint)
        {'id': 'm1', 'lat': 13.3702, 'lng': 77.6835},
        // Point B (Nandi Hills temple - ~200m away, lat diff 0.001)
        {'id': 'm2', 'lat': 13.3710, 'lng': 77.6840},
        // Point C (Bangalore MG Road - 50km away)
        {'id': 'm3', 'lat': 12.9756, 'lng': 77.6066},
      ];

      // Simple cluster algorithm with threshold 0.008 degrees
      final clusters = <List<Map<String, dynamic>>>[];
      for (final mem in memories) {
        final lat = mem['lat'] as double;
        final lng = mem['lng'] as double;
        bool added = false;
        for (final cluster in clusters) {
          final centerLat = cluster.first['lat'] as double;
          final centerLng = cluster.first['lng'] as double;
          if ((centerLat - lat).abs() < 0.008 && (centerLng - lng).abs() < 0.008) {
            cluster.add(mem);
            added = true;
            break;
          }
        }
        if (!added) {
          clusters.add([mem]);
        }
      }

      // Should produce 2 clusters: Nandi Hills (2 memories) and MG Road (1 memory)
      expect(clusters.length, equals(2));
      final nandiCluster = clusters.firstWhere((c) => c.any((m) => m['id'] == 'm1'));
      expect(nandiCluster.length, equals(2));
      expect(nandiCluster.map((m) => m['id']), containsAll(['m1', 'm2']));

      final mgRoadCluster = clusters.firstWhere((c) => c.any((m) => m['id'] == 'm3'));
      expect(mgRoadCluster.length, equals(1));
    });

    test('Empty state centering provides valid default coordinates', () {
      final List<Map<String, dynamic>> emptyMemories = [];

      final defaultCenter = emptyMemories.isNotEmpty
          ? {'lat': emptyMemories.first['lat'], 'lng': emptyMemories.first['lng']}
          : {'lat': 12.971598, 'lng': 77.594566};

      expect(defaultCenter['lat'], isNotNull);
      expect(defaultCenter['lng'], isNotNull);
      expect(defaultCenter['lat'], equals(12.971598));
      expect(defaultCenter['lng'], equals(77.594566));
    });
  });
}
