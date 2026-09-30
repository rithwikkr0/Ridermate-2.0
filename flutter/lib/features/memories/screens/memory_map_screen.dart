import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/real_map_view.dart';
import '../../../core/widgets/rm_image_helper.dart';
import '../../../core/router/app_router.dart';
import '../../../features/auth/controllers/auth_controller.dart';
import '../../../features/community/controllers/community_controller.dart';
import '../controllers/memory_controller.dart';
import '../models/memory_model.dart';

class MemoryMapScreen extends StatefulWidget {
  const MemoryMapScreen({super.key});

  @override
  State<MemoryMapScreen> createState() => _MemoryMapScreenState();
}

class _MemoryMapScreenState extends State<MemoryMapScreen> {
  MemoryModel? _tappedMemory;
  String? _selectedFriendId; // null = All, 'you' = Current User, or friendId

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authCtrl = context.read<AuthController>();
      final userId = authCtrl.currentUser?.id ?? 'default_user';
      context.read<MemoryController>().loadMemories(userId);
      context.read<CommunityController>().loadFriends();
    });
  }

  @override
  Widget build(BuildContext context) {
    final memoryCtrl = context.watch<MemoryController>();
    final communityCtrl = context.watch<CommunityController>();
    final authCtrl = context.watch<AuthController>();
    final currentUserId = authCtrl.currentUser?.id ?? 'default_user';
    final friends = communityCtrl.friends;

    // Filter memories based on selected friend chip
    List<MemoryModel> filteredMemories = memoryCtrl.memories
        .where((m) => m.latitude != null && m.longitude != null)
        .toList();

    if (_selectedFriendId == 'you') {
      filteredMemories = filteredMemories.where((m) => m.userId == currentUserId).toList();
    } else if (_selectedFriendId != null) {
      filteredMemories = filteredMemories.where((m) => m.userId == _selectedFriendId).toList();
    }

    // Auto-select first memory if current tapped is null or filtered out
    if (_tappedMemory != null && !filteredMemories.any((m) => m.id == _tappedMemory!.id)) {
      _tappedMemory = filteredMemories.isNotEmpty ? filteredMemories.first : null;
    } else if (_tappedMemory == null && filteredMemories.isNotEmpty) {
      _tappedMemory = filteredMemories.first;
    }

    final markers = filteredMemories.map((mem) {
      final point = LatLng(mem.latitude!, mem.longitude!);
      final isSelected = _tappedMemory?.id == mem.id;

      return Marker(
        point: point,
        width: isSelected ? 58 : 46,
        height: isSelected ? 58 : 46,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _tappedMemory = mem;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? AppColors.circuitOrange : AppColors.surfaceDark,
              border: Border.all(
                color: isSelected ? Colors.white : AppColors.circuitOrange,
                width: isSelected ? 2.5 : 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: isSelected ? const Color(0x99FF6B00) : const Color(0x55000000),
                  blurRadius: isSelected ? 12 : 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipOval(
              child: buildUniversalRideImage(
                mem.imagePath,
                fit: BoxFit.cover,
                width: isSelected ? 58 : 46,
                height: isSelected ? 58 : 46,
              ),
            ),
          ),
        ),
      );
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      body: Stack(
        children: [
          // ── Real OpenStreetMap view with custom memory photo markers ────
          RealMapView(
            initialZoom: 12.0,
            showControls: true,
            extraMarkers: markers,
          ),

          // ── Top Controls: Header + Friend Filter Strip ───────────────────
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.marginMobile,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.black.withValues(alpha: 0.65),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => context.pop(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceDark.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.map, size: 16, color: AppColors.circuitOrange),
                            const SizedBox(width: 6),
                            Text(
                              'Memory Map (${filteredMemories.length})',
                              style: AppTextStyles.headlineSm(color: AppColors.onSurface),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Friend List Filter Strip
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                    children: [
                      // All Chip
                      _buildFilterChip(
                        label: 'All (${memoryCtrl.memories.length})',
                        icon: Icons.public,
                        isSelected: _selectedFriendId == null,
                        onTap: () {
                          setState(() {
                            _selectedFriendId = null;
                          });
                        },
                      ),
                      const SizedBox(width: 8),

                      // You Chip
                      _buildFilterChip(
                        label: 'You',
                        icon: Icons.person,
                        isSelected: _selectedFriendId == 'you',
                        onTap: () {
                          setState(() {
                            _selectedFriendId = 'you';
                          });
                        },
                      ),
                      const SizedBox(width: 8),

                      // Friends Chips
                      ...friends.map((friend) {
                        final isSelected = _selectedFriendId == friend.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _buildFilterChip(
                            label: friend.fullName.isNotEmpty ? friend.fullName : friend.username,
                            avatarUrl: friend.photoUrl,
                            isSelected: isSelected,
                            onTap: () {
                              setState(() {
                                _selectedFriendId = isSelected ? null : friend.id;
                              });
                            },
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Bottom Tapped Memory Popup Card ─────────────────────────────
          if (_tappedMemory != null)
            Positioned(
              left: AppSpacing.marginMobile,
              right: AppSpacing.marginMobile,
              bottom: AppSpacing.marginMobile + 16,
              child: GlassCard(
                onPressed: () {
                  memoryCtrl.selectMemory(_tappedMemory!);
                  context.push(AppRoutes.memoryDetail);
                },
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: buildUniversalRideImage(
                            _tappedMemory!.imagePath,
                            fit: BoxFit.cover,
                            width: 64,
                            height: 64,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _tappedMemory!.caption.isNotEmpty
                                  ? _tappedMemory!.caption
                                  : 'Ride Memory',
                              style: AppTextStyles.bodyLg(color: Colors.white),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.place, size: 14, color: AppColors.circuitOrange),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _tappedMemory!.locationName ?? 'Geo-tagged location',
                                    style: AppTextStyles.bodySm(color: AppColors.onSurfaceVariant),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            if (_tappedMemory!.rideDistance != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${_tappedMemory!.rideDistance!.toStringAsFixed(1)} km · ${_formatDuration(_tappedMemory!.rideDuration)}',
                                style: AppTextStyles.labelCapsSm(color: AppColors.circuitOrange),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios,
                            size: 16, color: AppColors.circuitOrange),
                        onPressed: () {
                          memoryCtrl.selectMemory(_tappedMemory!);
                          context.push(AppRoutes.memoryDetail);
                        },
                      ),
                    ],
                  ),
                ),
              ).animate().slideY(begin: 0.3).fadeIn(),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    IconData? icon,
    String? avatarUrl,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.circuitOrange
              : AppColors.surfaceDark.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.circuitOrange : AppColors.glassBorder,
          ),
          boxShadow: isSelected
              ? [const BoxShadow(color: Color(0x66FF6B00), blurRadius: 8, offset: Offset(0, 2))]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (avatarUrl != null && avatarUrl.isNotEmpty) ...[
              ClipOval(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: buildUniversalRideImage(avatarUrl, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 6),
            ] else if (icon != null) ...[
              Icon(icon, size: 14, color: isSelected ? Colors.white : AppColors.circuitOrange),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTextStyles.labelCaps(
                color: isSelected ? Colors.white : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(int? seconds) {
    if (seconds == null || seconds <= 0) return '0m';
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    return '${minutes}m';
  }
}
