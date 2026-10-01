import 'dart:async';
import '../../../core/notifications/services/notification_service.dart';
import '../../../core/services/location_service.dart';
import '../../../providers/base_controller.dart';
import '../../community/models/squad_model.dart' as community;
import '../../community/repositories/sqlite_squad_repository.dart';
import '../models/group_ride_model.dart';

/// RiderMate 2.0 — Group Ride Controller
/// Manages Group Ride lifecycle, invitation state machine, location sharing
/// consent, and live member coordinate streaming.
///
/// Wire-up:
///   1. Construct with optional [squadRepo] and [currentUserId].
///   2. Call [setUser] after AuthController resolves the real user.
///   3. All DB persistence goes through [SqliteSquadRepository].
class GroupRideController extends BaseController {
  final LocationService locationService;
  final SqliteSquadRepository? squadRepo;

  String _currentUserId;
  String _currentUserName;

  StreamSubscription? _locationSubscription;

  GroupRideModel? _activeGroupRide;
  GroupRideModel? get activeGroupRide => _activeGroupRide;

  final List<GroupRideInvitation> _myInvitations = [];
  List<GroupRideInvitation> get myInvitations => List.unmodifiable(_myInvitations);

  bool _isLocationSharingEnabled = true;
  bool get isLocationSharingEnabled => _isLocationSharingEnabled;

  double _lastBroadcastLat = 0.0;
  double _lastBroadcastLng = 0.0;
  DateTime? _lastBroadcastTime;

  GroupRideController({
    LocationService? locationService,
    this.squadRepo,
    String currentUserId = '',
    String currentUserName = 'Rider',
  })  : locationService = locationService ?? const DeviceLocationService(),
        _currentUserId = currentUserId,
        _currentUserName = currentUserName;

  // ── Identity ──────────────────────────────────────────────────────────────

  /// Call this from [LiveGroupMapScreen] after reading the real user from
  /// [AuthController]. Updates current user identity without rebuilding.
  void setUser(String userId, String userName) {
    _currentUserId = userId;
    _currentUserName = userName.isNotEmpty ? userName : 'Rider';
  }

  // ── Create Group Ride ─────────────────────────────────────────────────────

  /// Creates a new Group Ride in memory and persists it to SQLite.
  ///
  /// [startTime] is a real [DateTime] — no more date/time string hacks.
  Future<GroupRideModel> createGroupRide({
    required String title,
    required String startLocation,
    required String destination,
    required DateTime startTime,
    String description = '',
  }) async {
    final rideId = 'grp_${DateTime.now().millisecondsSinceEpoch}';

    final newRide = GroupRideModel(
      id: rideId,
      title: title,
      startLocationName: startLocation,
      destinationName: destination,
      date: _formatDate(startTime),
      time: _formatTime(startTime),
      description: description,
      state: GroupRideState.active,
      createdByUserId: _currentUserId,
      members: [
        GroupRideMember(
          userId: _currentUserId,
          name: '$_currentUserName (You)',
          status: MemberStatus.sharingLocation,
          isSharingLocation: true,
          destinationName: destination,
          updatedAt: DateTime.now(),
        ),
      ],
    );

    _activeGroupRide = newRide;
    _startLocationBroadcaster();
    notifyListeners();

    // Persist to community GroupRide table if repo is wired
    if (squadRepo != null && _currentUserId.isNotEmpty) {
      final communityRide = community.GroupRideModel(
        id: rideId,
        creatorId: _currentUserId,
        creatorName: _currentUserName,
        title: title,
        description: description,
        startTime: startTime,
        startLocation: startLocation,
        destination: destination,
        isJoined: true,
        isSharingLocation: true,
        createdAt: DateTime.now(),
      );
      await squadRepo!.createGroupRide(communityRide);
    }

    return newRide;
  }

  // ── Invite Friend ─────────────────────────────────────────────────────────

  /// Invites a friend to the active group ride.
  ///
  /// Persists an invitation row to [group_ride_members] via
  /// [SqliteSquadRepository.joinGroupRide] and fires a social notification.
  Future<void> inviteFriend(String friendName, String friendUserId) async {
    if (_activeGroupRide == null) return;

    final newInv = GroupRideInvitation(
      id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
      groupRideId: _activeGroupRide!.id,
      rideTitle: _activeGroupRide!.title,
      inviterName: _currentUserName,
      inviteeUserId: friendUserId,
      status: InvitationStatus.pending,
      createdAt: DateTime.now(),
    );

    final updatedInvites = [..._activeGroupRide!.invitations, newInv];
    final updatedMembers = [
      ..._activeGroupRide!.members,
      GroupRideMember(
        userId: friendUserId,
        name: friendName,
        status: MemberStatus.invited,
        isSharingLocation: false,
        updatedAt: DateTime.now(),
      ),
    ];

    _activeGroupRide = _activeGroupRide!.copyWith(
      invitations: updatedInvites,
      members: updatedMembers,
    );
    notifyListeners();

    // Persist invitation as a pending member row
    if (squadRepo != null && friendUserId.isNotEmpty) {
      await squadRepo!.joinGroupRide(
        groupRideId: _activeGroupRide!.id,
        userId: friendUserId,
      );
    }

    // Fire a social push notification to the invitee
    NotificationService.instance.notifySocial(
      title: '🏍️ Group Ride Invitation',
      body: '$_currentUserName invited you to "${_activeGroupRide!.title}"',
      entityId: newInv.id,
      userId: friendUserId,
      cooldown: const Duration(minutes: 1),
    );
  }

  // ── Accept / Decline Invitation ───────────────────────────────────────────

  /// Accept an invitation to join a group ride.
  void acceptInvitation(String invitationId) {
    final invIdx = _myInvitations.indexWhere((i) => i.id == invitationId);
    if (invIdx == -1) return;

    _myInvitations[invIdx] =
        _myInvitations[invIdx].copyWith(status: InvitationStatus.accepted);

    final inv = _myInvitations[invIdx];

    _activeGroupRide = GroupRideModel(
      id: inv.groupRideId,
      title: inv.rideTitle,
      startLocationName: 'Current Location',
      destinationName: 'Group Destination',
      date: _formatDate(DateTime.now()),
      time: _formatTime(DateTime.now()),
      state: GroupRideState.active,
      createdByUserId: inv.inviterName,
      members: [
        GroupRideMember(
          userId: 'u_${inv.inviterName.toLowerCase().replaceAll(RegExp(r'\s+'), '_')}',
          name: inv.inviterName,
          status: MemberStatus.sharingLocation,
          isSharingLocation: true,
          updatedAt: DateTime.now(),
        ),
        GroupRideMember(
          userId: _currentUserId,
          name: '$_currentUserName (You)',
          status: MemberStatus.sharingLocation,
          isSharingLocation: true,
          updatedAt: DateTime.now(),
        ),
      ],
    );

    // Persist join in DB
    if (squadRepo != null && _currentUserId.isNotEmpty) {
      squadRepo!.joinGroupRide(
        groupRideId: inv.groupRideId,
        userId: _currentUserId,
      );
    }

    _startLocationBroadcaster();
    notifyListeners();
  }

  /// Decline an invitation.
  void declineInvitation(String invitationId) {
    final invIdx = _myInvitations.indexWhere((i) => i.id == invitationId);
    if (invIdx != -1) {
      _myInvitations[invIdx] =
          _myInvitations[invIdx].copyWith(status: InvitationStatus.declined);
      notifyListeners();
    }
  }

  // ── Location Sharing Toggle ───────────────────────────────────────────────

  /// Explicit privacy toggle for location sharing (ON/OFF).
  void toggleLocationSharing(bool isSharing) {
    _isLocationSharingEnabled = isSharing;
    if (_activeGroupRide != null) {
      final updatedMembers = _activeGroupRide!.members.map((m) {
        if (m.userId == _currentUserId) {
          return m.copyWith(
            isSharingLocation: isSharing,
            status: isSharing ? MemberStatus.sharingLocation : MemberStatus.joined,
          );
        }
        return m;
      }).toList();

      _activeGroupRide = _activeGroupRide!.copyWith(members: updatedMembers);
    }
    notifyListeners();
  }

  // ── Leave Group Ride ──────────────────────────────────────────────────────

  /// Leave the active group ride and stop GPS broadcasting.
  void leaveGroupRide() {
    _locationSubscription?.cancel();
    _locationSubscription = null;

    if (_activeGroupRide != null) {
      // Persist leave in DB
      if (squadRepo != null && _currentUserId.isNotEmpty) {
        squadRepo!.leaveGroupRide(
          groupRideId: _activeGroupRide!.id,
          userId: _currentUserId,
        );
      }

      final updatedMembers = _activeGroupRide!.members.map((m) {
        if (m.userId == _currentUserId) {
          return m.copyWith(
            status: MemberStatus.left,
            isSharingLocation: false,
          );
        }
        return m;
      }).toList();

      _activeGroupRide = _activeGroupRide!.copyWith(
        members: updatedMembers,
        state: GroupRideState.completed,
      );
    }
    notifyListeners();
  }

  // ── Location Broadcaster ──────────────────────────────────────────────────

  /// Battery- & movement-throttled live location broadcaster.
  void _startLocationBroadcaster() {
    _locationSubscription?.cancel();
    _locationSubscription = locationService.getLocationStream().listen(
      (point) {
        if (!point.isValid) return;

        final now = DateTime.now();
        final distChanged =
            (_lastBroadcastLat - point.latitude).abs() > 0.0001 ||
                (_lastBroadcastLng - point.longitude).abs() > 0.0001;
        final timeElapsed = _lastBroadcastTime == null ||
            now.difference(_lastBroadcastTime!).inSeconds >= 5;

        if (distChanged || timeElapsed) {
          _lastBroadcastLat = point.latitude;
          _lastBroadcastLng = point.longitude;
          _lastBroadcastTime = now;

          if (_activeGroupRide != null && _isLocationSharingEnabled) {
            final updatedMembers = _activeGroupRide!.members.map((m) {
              if (m.userId == _currentUserId) {
                return m.copyWith(
                  latitude: point.latitude,
                  longitude: point.longitude,
                  speedKmh: point.speed,
                  heading: point.heading,
                  updatedAt: now,
                );
              }
              return m;
            }).toList();

            _activeGroupRide = _activeGroupRide!.copyWith(members: updatedMembers);

            // Push location update to DB for persistence
            if (squadRepo != null && _currentUserId.isNotEmpty) {
              squadRepo!.updateGroupRideLocation(
                groupRideId: _activeGroupRide!.id,
                userId: _currentUserId,
                lat: point.latitude,
                lng: point.longitude,
                isSharing: true,
              );
            }

            notifyListeners();
          }
        }
      },
      onError: (_) {},
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _formatDate(DateTime dt) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour == 0
        ? 12
        : dt.hour > 12
            ? dt.hour - 12
            : dt.hour;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour < 12 ? 'AM' : 'PM';
    return '$hour:$min $period';
  }

  @override
  void dispose() {
    _locationSubscription?.cancel();
    super.dispose();
  }
}
