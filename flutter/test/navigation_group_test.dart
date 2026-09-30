import 'package:flutter_test/flutter_test.dart';
import 'package:ridermate/features/maps/models/group_ride_model.dart';
import 'package:ridermate/features/maps/services/nominatim_place_search_service.dart';
import 'package:ridermate/features/maps/services/osrm_routing_service.dart';
import 'package:ridermate/features/maps/controllers/group_ride_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 4: Navigation, Solo Ride & Group Ride Unit Tests', () {

    test('NominatimPlaceSearchService returns places or fallback list', () async {
      final searchService = NominatimPlaceSearchService();
      final recents = await searchService.getRecentSearches();
      expect(recents.isNotEmpty, isTrue);
      expect(recents.first.latitude, isNotNull);
      expect(recents.first.longitude, isNotNull);
    });

    test('OsrmRoutingService generates routes with points, distance & duration', () async {
      final routingService = OsrmRoutingService();
      final routes = await routingService.planRoutes(
        startLat: 12.971598,
        startLng: 77.594566,
        destLat: 13.3702,
        destLng: 77.6835,
      );

      expect(routes.isNotEmpty, isTrue);
      final primary = routes.first;
      expect(primary.points.length, greaterThan(1));
      expect(primary.distanceKm, greaterThan(0));
      expect(primary.estimatedDuration.inMinutes, greaterThan(0));
    });

    test('GroupRideController initializes with clean state and no hardcoded invitations', () {
      final controller = GroupRideController(currentUserId: 'u_test', currentUserName: 'Tester');
      expect(controller.myInvitations.isEmpty, isTrue);
      expect(controller.activeGroupRide, isNull);
    });

    test('GroupRide creation sets active state and adds creator as member', () async {
      final controller = GroupRideController(currentUserId: 'user_1', currentUserName: 'Rithwik');
      final ride = await controller.createGroupRide(
        title: 'Nandi Pass Ride',
        startLocation: 'Bangalore',
        destination: 'Nandi Hills',
        startTime: DateTime.now().add(const Duration(days: 1)),
      );

      expect(ride.state, equals(GroupRideState.active));
      expect(ride.members.length, equals(1));
      expect(ride.members.first.name, contains('Rithwik'));
      expect(ride.members.first.isSharingLocation, isTrue);
    });

    test('Friend invitation updates invitation state machine', () async {
      final controller = GroupRideController(currentUserId: 'u_host', currentUserName: 'Host');
      await controller.createGroupRide(
        title: 'Coast Ride',
        startLocation: 'Point A',
        destination: 'Point B',
        startTime: DateTime.now().add(const Duration(days: 2)),
      );

      controller.inviteFriend('Rahul', 'u_rahul');
      expect(controller.activeGroupRide!.members.length, equals(2));
      expect(controller.activeGroupRide!.members.last.status, equals(MemberStatus.invited));
    });

    test('Explicit location sharing privacy toggle updates consent state', () async {
      final controller = GroupRideController(currentUserId: 'u_1', currentUserName: 'User');
      await controller.createGroupRide(
        title: 'Privacy Test',
        startLocation: 'Start',
        destination: 'End',
        startTime: DateTime.now().add(const Duration(hours: 3)),
      );

      expect(controller.isLocationSharingEnabled, isTrue);
      controller.toggleLocationSharing(false);
      expect(controller.isLocationSharingEnabled, isFalse);

      final myMember = controller.activeGroupRide!.members.firstWhere((m) => m.name.contains('(You)'));
      expect(myMember.isSharingLocation, isFalse);
    });

    test('Leaving group ride updates member status to left', () async {
      final controller = GroupRideController(currentUserId: 'u_1', currentUserName: 'User');
      await controller.createGroupRide(
        title: 'Leave Test',
        startLocation: 'Start',
        destination: 'End',
        startTime: DateTime.now().add(const Duration(hours: 1)),
      );

      controller.leaveGroupRide();
      final myMember = controller.activeGroupRide!.members.firstWhere((m) => m.name.contains('(You)'));
      expect(myMember.status, equals(MemberStatus.left));
      expect(myMember.isSharingLocation, isFalse);
    });
  });
}
