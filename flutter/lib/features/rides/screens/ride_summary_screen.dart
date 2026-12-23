import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import 'success_ride_saved_screen.dart';
import '../../../core/widgets/real_map_view.dart';
import '../../../core/router/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../controllers/ride_controller.dart';
import '../../../core/utils/geo_utils.dart';

class RideSummaryScreen extends StatelessWidget {
  const RideSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ride = context.watch<RideController>().selectedRide;
    if (ride == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ride Summary')),
        body: const Center(child: Text('Select a saved ride from history.')),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              color: AppColors.surfaceDark.withValues(alpha: 0.6),
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurfaceVariant),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(AppRoutes.rideHistory),
        ),
        title: Text(
          'Ride Summary',
          style: AppTextStyles.headlineMd(color: AppColors.onSurface),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.note_add, color: AppColors.circuitOrange),
            onPressed: () => context.push(AppRoutes.createMemory),
          ),
        ],
      ),
      body: Stack(
        children: [
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.marginMobile,
                AppSpacing.md,
                AppSpacing.marginMobile,
                100, // bottom nav clearance
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Route Map — real FlutterMap with recorded GPS polyline
                  Builder(
                    builder: (context) {
                      final polylinePoints = ride.routePoints
                          .map((p) => LatLng(p.latitude, p.longitude))
                          .toList();
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: SizedBox(
                          height: 250,
                          child: ride.routePoints.isEmpty
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: AppColors.glassBorder,
                                    ),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.map_rounded,
                                          color: AppColors.circuitOrange,
                                          size: 48,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'No GPS points recorded',
                                          style: AppTextStyles.statLabel(
                                            color: AppColors.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : RealMapView(
                                  initialZoom: ride.distanceKm < 1
                                      ? 16.0
                                      : 12.0,
                                  showControls: false,
                                  followUserLocation: false,
                                  polylinePoints: polylinePoints,
                                ),
                        ),
                      );
                    },
                  ), // end Builder
                  const SizedBox(height: AppSpacing.sm),
                  // Origin / Destination info
                  if (ride.origin.isNotEmpty ||
                      ride.destination.isNotEmpty) ...[
                    GlassCard(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        children: [
                          Column(
                            children: [
                              const Icon(
                                Icons.my_location,
                                color: AppColors.circuitOrange,
                                size: 16,
                              ),
                              Container(
                                width: 1,
                                height: 20,
                                color: AppColors.glassBorder,
                              ),
                              const Icon(
                                Icons.place,
                                color: Colors.redAccent,
                                size: 16,
                              ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ride.origin.isEmpty
                                      ? 'Unknown origin'
                                      : ride.origin,
                                  style: AppTextStyles.bodyMd(
                                    color: AppColors.onSurface,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  ride.destination.isEmpty
                                      ? 'Unknown destination'
                                      : ride.destination,
                                  style: AppTextStyles.bodyMd(
                                    color: AppColors.onSurface,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 300.ms, delay: 50.ms),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  for (final item in [
                    ('Distance', rideDistance(ride.distanceKm)),
                    (
                      'Duration',
                      GeoUtils.formatDuration(ride.duration.inMilliseconds),
                    ),
                    (
                      'Average speed',
                      '${ride.averageSpeedKmh.toStringAsFixed(1)} km/h',
                    ),
                    (
                      'Maximum speed',
                      !ride.maxSpeedKmh.isFinite ||
                              ride.maxSpeedKmh < 0.05 ||
                              ride.maxSpeedKmh < ride.averageSpeedKmh
                          ? 'Not recorded'
                          : '${ride.maxSpeedKmh.toStringAsFixed(1)} km/h',
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 12,
                        children: [
                          Text(item.$1),
                          Text(
                            item.$2,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: 24),
                  Text(
                    rideComparison(ride, context.watch<RideController>().rides),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => context.push(AppRoutes.successRide),
                    child: const Text('View saved record'),
                  ),
                  OutlinedButton(
                    onPressed: () => context.push(AppRoutes.createMemory),
                    child: const Text('Add ride notes'),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.home),
                    child: const Text('Home'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
