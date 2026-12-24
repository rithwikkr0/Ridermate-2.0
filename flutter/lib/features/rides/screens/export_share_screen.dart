import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../core/router/app_router.dart';
import '../controllers/ride_controller.dart';
import 'success_ride_saved_screen.dart';

class ExportShareScreen extends StatelessWidget {
  const ExportShareScreen({super.key});

  String _toGpx(RideController ctrl) {
    final ride = ctrl.selectedRide!;
    final buf = StringBuffer()
      ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
      ..writeln('<gpx version="1.1" creator="RiderMate 2.0">')
      ..writeln('  <trk><name>${ride.title}</name><trkseg>');
    for (final p in ride.routePoints) {
      buf.writeln('    <trkpt lat="${p.latitude}" lon="${p.longitude}"></trkpt>');
    }
    buf.writeln('  </trkseg></trk></gpx>');
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<RideController>();
    final ride = ctrl.selectedRide;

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
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.rideHistory),
        ),
        title: Text('Export & Share', style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.7, -0.4),
                radius: 1.2,
                colors: [Color(0x0DFF6B00), Colors.transparent],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.marginMobile),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlassCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: ride == null
                        ? Text(
                            'Select a completed ride from history to export or share.',
                            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Preview', style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
                              const SizedBox(height: AppSpacing.sm),
                              Text(ride.title, style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
                              const SizedBox(height: AppSpacing.md),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Column(
                                    children: [
                                      Text(rideDistance(ride.distanceKm), style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
                                      Text('DISTANCE', style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
                                    ],
                                  ),
                                  Column(
                                    children: [
                                      Text(
                                        GeoUtils.formatDuration(ride.duration.inMilliseconds),
                                        style: AppTextStyles.headlineMd(color: AppColors.onSurface),
                                      ),
                                      Text('TIME', style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                  ).animate().fadeIn(duration: 300.ms).slideY(),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Export Options', style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
                  const SizedBox(height: AppSpacing.md),
                  _buildExportOption(
                    context,
                    icon: Icons.share,
                    title: 'Share Ride Summary',
                    subtitle: ride == null ? 'Select a ride first' : 'Share real distance, duration, and speed',
                    onTap: ride == null
                        ? null
                        : () => Share.share(
                              '${ride.title} — ${rideDistance(ride.distanceKm)} in ${GeoUtils.formatDuration(ride.duration.inMilliseconds)} (Avg ${ride.averageSpeedKmh.toStringAsFixed(1)} km/h) · RiderMate 2.0',
                            ),
                  ),
                  _buildExportOption(
                    context,
                    icon: Icons.map,
                    title: 'Share GPX Route',
                    subtitle: ride == null || ride.routePoints.isEmpty
                        ? 'No recorded GPS points'
                        : '${ride.routePoints.length} recorded GPS points',
                    onTap: ride == null || ride.routePoints.isEmpty
                        ? null
                        : () => Share.share(_toGpx(ctrl), subject: '${ride.title}.gpx'),
                  ),
                  _buildExportOption(
                    context,
                    icon: Icons.auto_stories,
                    title: 'View Ride Story',
                    subtitle: 'Open full-screen summary card',
                    onTap: () => context.push(AppRoutes.rideStory),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: GlassCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.circuitOrange),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                      Text(subtitle, style: AppTextStyles.caption(color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: AppColors.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
