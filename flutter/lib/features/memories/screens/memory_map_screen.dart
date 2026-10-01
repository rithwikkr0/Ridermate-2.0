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
import '../../../core/utils/date_formatters.dart';
import '../../../features/auth/controllers/auth_controller.dart';
import '../../../features/community/controllers/community_controller.dart';
import '../controllers/memory_controller.dart';
import '../models/memory_model.dart';

/// Helper model for grouping memories in close geographical proximity
class MemoryCluster {
  final LatLng center;
  final List<MemoryModel> memories;

  MemoryCluster({required this.center, required this.memories});
}

class MemoryMapScreen extends StatefulWidget {
  const MemoryMapScreen({super.key});

  @override
  State<MemoryMapScreen> createState() => _MemoryMapScreenState();
}

class _MemoryMapScreenState extends State<MemoryMapScreen> {
  final MapController _mapController = MapController();
  MemoryModel? _tappedMemory;
  MemoryCluster? _tappedCluster;
  int _clusterIndex = 0;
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
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  List<MemoryCluster> _clusterMemories(List<MemoryModel> memories, {double threshold = 0.008}) {
    final clusters = <MemoryCluster>[];
    for (final mem in memories) {
      final lat = mem.latitude!;
      final lng = mem.longitude!;
      bool added = false;
      for (final cluster in clusters) {
        final dLat = (cluster.center.latitude - lat).abs();
        final dLng = (cluster.center.longitude - lng).abs();
        if (dLat < threshold && dLng < threshold) {
          cluster.memories.add(mem);
          added = true;
          break;
        }
      }
      if (!added) {
        clusters.add(MemoryCluster(center: LatLng(lat, lng), memories: [mem]));
      }
    }
    return clusters;
  }

  @override
  Widget build(BuildContext context) {
    final memoryCtrl = context.watch<MemoryController>();
    final communityCtrl = context.watch<CommunityController>();
    final authCtrl = context.watch<AuthController>();
    final currentUserId = authCtrl.currentUser?.id ?? 'default_user';
    final friends = communityCtrl.friends;

    // Filter memories with valid coordinates (exclude 0,0 Null Island)
    List<MemoryModel> validMemories = memoryCtrl.memories.where((m) {
      if (m.latitude == null || m.longitude == null) return false;
      if (m.latitude!.abs() < 0.0001 && m.longitude!.abs() < 0.0001) return false;
      return true;
    }).toList();

    // Apply friend/user filter
    if (_selectedFriendId == 'you') {
      validMemories = validMemories.where((m) => m.userId == currentUserId).toList();
    } else if (_selectedFriendId != null) {
      validMemories = validMemories.where((m) => m.userId == _selectedFriendId).toList();
    }

    // Cluster memories
    final clusters = _clusterMemories(validMemories);

    // Initial center: first memory coordinate or default city
    final LatLng initialCenter = validMemories.isNotEmpty
        ? LatLng(validMemories.first.latitude!, validMemories.first.longitude!)
        : const LatLng(12.971598, 77.594566);

    // Synchronize tapped memory
    if (_tappedMemory != null && !validMemories.any((m) => m.id == _tappedMemory!.id)) {
      _tappedMemory = validMemories.isNotEmpty ? validMemories.first : null;
      _tappedCluster = null;
      _clusterIndex = 0;
    } else if (_tappedMemory == null && validMemories.isNotEmpty) {
      _tappedMemory = validMemories.first;
      _tappedCluster = clusters.firstWhere(
        (c) => c.memories.any((m) => m.id == _tappedMemory!.id),
        orElse: () => clusters.first,
      );
      _clusterIndex = 0;
    }

    // Build cluster and single markers
    final markers = clusters.map((cluster) {
      final isSingle = cluster.memories.length == 1;
      final displayMemory = isSingle
          ? cluster.memories.first
          : (cluster.memories.any((m) => m.id == _tappedMemory?.id)
              ? _tappedMemory!
              : cluster.memories.first);
      final isSelected = cluster.memories.any((m) => m.id == _tappedMemory?.id);

      final markerSize = isSelected ? 58.0 : 46.0;

      return Marker(
        point: cluster.center,
        width: markerSize + 12,
        height: markerSize + 12,
        child: GestureDetector(
          onTap: () {
            setState(() {
              _tappedCluster = cluster;
              _clusterIndex = cluster.memories.indexWhere((m) => m.id == displayMemory.id);
              if (_clusterIndex == -1) _clusterIndex = 0;
              _tappedMemory = cluster.memories[_clusterIndex];
            });
            _mapController.move(cluster.center, _mapController.camera.zoom);
          },
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: markerSize,
                height: markerSize,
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
                    displayMemory.thumbnailPath ?? displayMemory.imagePath,
                    fit: BoxFit.cover,
                    width: markerSize,
                    height: markerSize,
                  ),
                ),
              ),
              // Cluster count badge
              if (cluster.memories.length > 1)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.circuitOrange,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black45,
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      '${cluster.memories.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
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
            mapController: _mapController,
            initialCenter: initialCenter,
            initialZoom: 12.0,
            showControls: true,
            disableRotation: true,
            followUserLocation: false,
            extraMarkers: markers,
          ),

          // ── Empty State Centering ─────────────────────────────────────────
          if (validMemories.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.marginMobile),
                child: GlassCard(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.explore_off_outlined,
                          size: 48,
                          color: AppColors.circuitOrange,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No Memories on Map',
                          style: AppTextStyles.headlineSm(color: AppColors.onSurface),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Memories with GPS locations will appear here as interactive photo markers.',
                          style: AppTextStyles.bodySm(color: AppColors.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.circuitOrange,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.add_a_photo, size: 18),
                          label: const Text('Add Memory'),
                          onPressed: () => context.push(AppRoutes.createMemory),
                        ),
                      ],
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 300.ms),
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
                              'Memory Map (${validMemories.length})',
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

          // ── Bottom Tapped Memory Popup / Bottom Sheet Card ────────────────
          if (_tappedMemory != null)
            Positioned(
              left: AppSpacing.marginMobile,
              right: AppSpacing.marginMobile,
              bottom: AppSpacing.marginMobile + 16,
              child: GlassCard(
                onPressed: () {
                  _showMemoryBottomSheet(context, _tappedMemory!);
                },
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Cluster pagination bar if multiple memories in tapped cluster
                      if (_tappedCluster != null && _tappedCluster!.memories.length > 1) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Location (${_clusterIndex + 1}/${_tappedCluster!.memories.length})',
                              style: AppTextStyles.labelCapsSm(color: AppColors.circuitOrange),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.chevron_left, size: 20, color: Colors.white70),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () {
                                    setState(() {
                                      _clusterIndex = (_clusterIndex - 1 + _tappedCluster!.memories.length) %
                                          _tappedCluster!.memories.length;
                                      _tappedMemory = _tappedCluster!.memories[_clusterIndex];
                                    });
                                  },
                                ),
                                const SizedBox(width: 12),
                                IconButton(
                                  icon: const Icon(Icons.chevron_right, size: 20, color: Colors.white70),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () {
                                    setState(() {
                                      _clusterIndex = (_clusterIndex + 1) % _tappedCluster!.memories.length;
                                      _tappedMemory = _tappedCluster!.memories[_clusterIndex];
                                    });
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: SizedBox(
                              width: 68,
                              height: 68,
                              child: buildUniversalRideImage(
                                _tappedMemory!.thumbnailPath ?? _tappedMemory!.imagePath,
                                fit: BoxFit.cover,
                                width: 68,
                                height: 68,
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
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.calendar_today_outlined, size: 12, color: AppColors.onSurfaceVariant),
                                    const SizedBox(width: 4),
                                    Text(
                                      DateFormatters.formatDate(_tappedMemory!.createdAt),
                                      style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant),
                                    ),
                                    if (_tappedMemory!.rideDistance != null) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        '· ${_tappedMemory!.rideDistance!.toStringAsFixed(1)} km',
                                        style: AppTextStyles.labelCapsSm(color: AppColors.circuitOrange),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward_ios,
                                size: 16, color: AppColors.circuitOrange),
                            onPressed: () {
                              _showMemoryBottomSheet(context, _tappedMemory!);
                            },
                          ),
                        ],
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

  void _showMemoryBottomSheet(BuildContext context, MemoryModel memory) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceDark,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: AppColors.glassBorder),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Full Photo preview
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  width: double.infinity,
                  height: 200,
                  child: buildUniversalRideImage(
                    memory.imagePath,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Caption
              if (memory.caption.isNotEmpty)
                Text(
                  memory.caption,
                  style: AppTextStyles.headlineSm(color: Colors.white),
                ),
              const SizedBox(height: 8),

              // Date & Location Info Row
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 14, color: AppColors.circuitOrange),
                  const SizedBox(width: 6),
                  Text(
                    DateFormatters.formatDateTime(memory.createdAt),
                    style: AppTextStyles.bodySm(color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.place, size: 14, color: AppColors.circuitOrange),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      memory.locationName ??
                          '${memory.latitude?.toStringAsFixed(4)}, ${memory.longitude?.toStringAsFixed(4)}',
                      style: AppTextStyles.bodySm(color: AppColors.onSurfaceVariant),
                    ),
                  ),
                ],
              ),

              if (memory.rideDistance != null) ...[
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.directions_bike, size: 14, color: AppColors.circuitOrange),
                    const SizedBox(width: 6),
                    Text(
                      '${memory.rideDistance!.toStringAsFixed(1)} km · ${_formatDuration(memory.rideDuration)}',
                      style: AppTextStyles.labelCapsSm(color: AppColors.circuitOrange),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 20),

              // Action button to view full detail
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.circuitOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.photo_library, size: 18),
                  label: const Text('View Full Memory'),
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.read<MemoryController>().selectMemory(memory);
                    context.push(AppRoutes.memoryDetail);
                  },
                ),
              ),
            ],
          ),
        );
      },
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
