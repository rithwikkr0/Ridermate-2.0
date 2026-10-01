import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/real_map_view.dart';
import '../../../core/utils/date_formatters.dart';
import '../../auth/controllers/auth_controller.dart';
import '../../community/controllers/community_controller.dart';
import '../../community/models/friend_model.dart';
import '../controllers/group_ride_controller.dart';
import '../models/group_ride_model.dart';

class LiveGroupMapScreen extends StatefulWidget {
  const LiveGroupMapScreen({super.key});

  @override
  State<LiveGroupMapScreen> createState() => _LiveGroupMapScreenState();
}

class _LiveGroupMapScreenState extends State<LiveGroupMapScreen> {
  late final GroupRideController _groupController;
  bool _controllerInitialized = false;

  @override
  void initState() {
    super.initState();
    _groupController = GroupRideController();
    _groupController.addListener(_onControllerUpdate);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Wire real user identity once the widget tree is available
    if (!_controllerInitialized) {
      _controllerInitialized = true;
      final authCtrl = context.read<AuthController>();
      final user = authCtrl.currentUser;
      if (user != null) {
        _groupController.setUser(user.id, user.fullName);
      }
    }
  }

  @override
  void dispose() {
    _groupController.removeListener(_onControllerUpdate);
    _groupController.dispose();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) setState(() {});
  }

  // ── Create Ride Modal ─────────────────────────────────────────────────────

  void _showCreateRideModal() {
    final authCtrl = context.read<AuthController>();
    final communityCtrl = context.read<CommunityController>();
    final user = authCtrl.currentUser;

    // Real friends from the community controller
    final List<FriendModel> friendList = communityCtrl.friends;

    // Track which friends are selected for invitation
    final Map<String, bool> selectedFriends = {
      for (final f in friendList) f.friendId: false,
    };

    final titleCtrl = TextEditingController();
    final fromCtrl = TextEditingController(text: 'Current Location');
    final destCtrl = TextEditingController();
    DateTime? pickedDateTime;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.85,
            ),
            padding: EdgeInsets.only(
              left: AppSpacing.marginMobile,
              right: AppSpacing.marginMobile,
              top: AppSpacing.lg,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceDark.withValues(alpha: 0.95),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CREATE GROUP RIDE',
                    style: AppTextStyles.headlineSm(color: AppColors.circuitOrange),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Ride Name
                  TextField(
                    controller: titleCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Ride Name',
                      labelStyle: TextStyle(color: AppColors.onSurfaceVariant),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // From / To
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: fromCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'FROM',
                            labelStyle: TextStyle(color: AppColors.onSurfaceVariant),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: destCtrl,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            labelText: 'TO',
                            labelStyle: TextStyle(color: AppColors.onSurfaceVariant),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Date & Time Picker
                  GestureDetector(
                    onTap: () async {
                      final now = DateTime.now();
                      final date = await showDatePicker(
                        context: context,
                        initialDate: now.add(const Duration(days: 1)),
                        firstDate: now,
                        lastDate: now.add(const Duration(days: 365)),
                        builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: AppColors.circuitOrange,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (date == null) return;
                      if (!context.mounted) return;
                      final time = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 7, minute: 0),
                        builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: const ColorScheme.dark(
                              primary: AppColors.circuitOrange,
                            ),
                          ),
                          child: child!,
                        ),
                      );
                      if (time == null) return;
                      setModalState(() {
                        pickedDateTime = DateTime(
                          date.year,
                          date.month,
                          date.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.glassBorder),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: AppColors.onSurfaceVariant, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            pickedDateTime != null
                                ? _formatDateTime(pickedDateTime!)
                                : 'Pick Date & Time',
                            style: TextStyle(
                              color: pickedDateTime != null ? Colors.white : AppColors.onSurfaceVariant,
                            ),
                          ),

                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Friends List
                  if (friendList.isEmpty)
                    Text(
                      'No friends found. Add friends via the Community tab.',
                      style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                    )
                  else ...[
                    Text('ADD FRIENDS', style: AppTextStyles.labelCaps(color: AppColors.circuitOrange)),
                    const SizedBox(height: AppSpacing.sm),
                    ...friendList.map(
                      (f) => CheckboxListTile(
                        activeColor: AppColors.circuitOrange,
                        title: Text(
                          f.fullName.isNotEmpty ? f.fullName : f.username,
                          style: const TextStyle(color: Colors.white),
                        ),
                        value: selectedFriends[f.friendId] ?? false,
                        onChanged: (val) {
                          setModalState(() {
                            selectedFriends[f.friendId] = val ?? false;
                          });
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),

                  // Create Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.circuitOrange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () async {
                        final title = titleCtrl.text.trim();
                        final from = fromCtrl.text.trim();
                        final dest = destCtrl.text.trim();
                        final startTime = pickedDateTime ?? DateTime.now().add(const Duration(hours: 1));

                        if (title.isEmpty) return;

                        // Set real user identity before creating
                        if (user != null) {
                          _groupController.setUser(user.id, user.fullName);
                        }

                        Navigator.pop(ctx);

                        await _groupController.createGroupRide(
                          title: title,
                          startLocation: from.isNotEmpty ? from : 'Current Location',
                          destination: dest,
                          startTime: startTime,
                        );

                        // Invite selected friends using real IDs and names
                        for (final f in friendList) {
                          if (selectedFriends[f.friendId] == true) {
                            final name = f.fullName.isNotEmpty ? f.fullName : f.username;
                            await _groupController.inviteFriend(name, f.friendId);
                          }
                        }
                      },
                      child: Text(
                        'CREATE GROUP RIDE & SEND INVITATIONS',
                        style: AppTextStyles.labelCaps(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return DateFormatters.formatDateTime(dt);
  }

  // ── Map Markers ───────────────────────────────────────────────────────────

  List<Marker> _buildMemberMarkers() {
    final ride = _groupController.activeGroupRide;
    if (ride == null) return [];

    final List<Marker> markers = [];
    for (var member in ride.members) {
      if (member.isSharingLocation &&
          member.status == MemberStatus.sharingLocation &&
          member.latitude != 0.0 &&
          member.longitude != 0.0) {
        markers.add(
          Marker(
            point: LatLng(member.latitude, member.longitude),
            width: 70,
            height: 70,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.circuitOrange),
                  ),
                  child: Text(
                    member.name.split(' ').first,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(Icons.location_on, color: AppColors.circuitOrange, size: 28),
              ],
            ),
          ),
        );
      }
    }
    return markers;
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final authCtrl = context.watch<AuthController>();
    final user = authCtrl.currentUser;

    // Keep controller identity in sync with live auth state
    if (user != null) {
      _groupController.setUser(user.id, user.fullName);
    }

    final activeRide = _groupController.activeGroupRide;
    final invitations = _groupController.myInvitations;

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () => context.pop(),
        ),
        title: Text('Group Ride Details', style: AppTextStyles.headlineMd()),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppColors.circuitOrange),
            onPressed: _showCreateRideModal,
          ),
        ],
      ),
      body: Stack(
        children: [
          // Real OpenStreetMap Layer with Group Member Location Pins
          RealMapView(
            initialZoom: 14.0,
            showControls: true,
            followUserLocation: true,
            extraMarkers: _buildMemberMarkers(),
          ),

          // Pending Invitations Card Banner
          if (invitations.any((i) => i.status == InvitationStatus.pending))
            Positioned(
              top: 90,
              left: AppSpacing.marginMobile,
              right: AppSpacing.marginMobile,
              child: GlassCard(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'GROUP RIDE INVITATION',
                        style: AppTextStyles.labelCaps(color: AppColors.circuitOrange),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        invitations
                            .firstWhere((i) => i.status == InvitationStatus.pending)
                            .rideTitle,
                        style: AppTextStyles.bodyLg(color: Colors.white),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.circuitOrange),
                              onPressed: () {
                                final inv = invitations.firstWhere(
                                    (i) => i.status == InvitationStatus.pending);
                                _groupController.acceptInvitation(inv.id);
                              },
                              child: const Text('ACCEPT',
                                  style: TextStyle(color: Colors.white)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white),
                              onPressed: () {
                                final inv = invitations.firstWhere(
                                    (i) => i.status == InvitationStatus.pending);
                                _groupController.declineInvitation(inv.id);
                              },
                              child: const Text('DECLINE'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

          // Bottom Squad Panel
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.marginMobile),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceDark.withValues(alpha: 0.92),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    border: Border(top: BorderSide(color: AppColors.glassBorder)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                activeRide != null
                                    ? activeRide.title.toUpperCase()
                                    : 'NO ACTIVE GROUP RIDE',
                                style: AppTextStyles.labelCaps(
                                    color: AppColors.circuitOrange),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (activeRide != null) ...[
                              const SizedBox(width: AppSpacing.sm),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'LOCATION SHARING',
                                    style: AppTextStyles.labelCapsSm(
                                        color: AppColors.onSurfaceVariant),
                                  ),
                                  const SizedBox(width: 4),
                                  Switch(
                                    value: _groupController.isLocationSharingEnabled,
                                    activeThumbColor: AppColors.circuitOrange,
                                    onChanged: (val) =>
                                        _groupController.toggleLocationSharing(val),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),

                        if (activeRide == null) ...[
                          Text(
                            'Create or join a group ride to view real-time squad locations.',
                            style: AppTextStyles.bodyMd(
                                color: AppColors.onSurfaceVariant),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.circuitOrange,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _showCreateRideModal,
                            child: Text('CREATE GROUP RIDE',
                                style: AppTextStyles.labelCaps()),
                          ),
                        ] else ...[
                          Text('SQUAD MEMBERS',
                              style: AppTextStyles.labelCapsSm(
                                  color: AppColors.onSurfaceVariant)),
                          const SizedBox(height: AppSpacing.sm),
                          ...activeRide.members.map(
                            (member) => _buildMemberTile(member),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.redAccent),
                            icon: const Icon(Icons.exit_to_app,
                                color: Colors.redAccent),
                            label: const Text('LEAVE GROUP RIDE'),
                            onPressed: () => _groupController.leaveGroupRide(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ).animate().slideY(begin: 1.0, duration: 300.ms).fadeIn(),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberTile(GroupRideMember member) {
    final isSharing =
        member.isSharingLocation && member.status == MemberStatus.sharingLocation;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: isSharing ? AppColors.circuitOrange : Colors.grey,
            child: Icon(
              isSharing ? Icons.person : Icons.person_off,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: AppTextStyles.bodyLg().copyWith(
                    color: member.name.contains('(You)')
                        ? AppColors.circuitOrange
                        : AppColors.onSurface,
                  ),
                ),
                Text(
                  isSharing ? 'Sharing Live GPS' : 'Location sharing unavailable',
                  style: AppTextStyles.bodyMd().copyWith(
                    color: isSharing ? Colors.greenAccent : AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (isSharing)
            Text(
              '${member.speedKmh.toStringAsFixed(0)} km/h',
              style: AppTextStyles.statLabel().copyWith(color: AppColors.onSurface),
            ),
        ],
      ),
    );
  }
}
