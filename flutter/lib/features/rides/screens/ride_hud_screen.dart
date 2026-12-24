import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/geo_utils.dart';
import '../controllers/ride_controller.dart';

class RideHudScreen extends StatelessWidget {
  const RideHudScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<RideController>();
    final active = ctrl.isTracking || ctrl.isPaused;
    final speed = active ? ctrl.currentSpeedKmh : 0.0;
    final distanceKm = active ? ctrl.distanceKm : 0.0;
    final durationMs = active ? ctrl.duration.inMilliseconds : 0;
    final maxSpeed = active ? ctrl.maxSpeedKmh : 0.0;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.marginMobile),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    tooltip: 'Close HUD',
                    icon: const Icon(Icons.close, color: AppColors.onSurfaceVariant, size: 32),
                    onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.circuitOrange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      ctrl.isTracking
                          ? 'LIVE TRACKING'
                          : (ctrl.isPaused ? 'PAUSED' : 'NO ACTIVE RIDE'),
                      style: AppTextStyles.labelCaps(color: AppColors.circuitOrange),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    speed.toStringAsFixed(1),
                    style: const TextStyle(
                      fontFamily: 'Hanken Grotesk',
                      fontSize: 120,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ).animate().fadeIn(duration: 300.ms),
                  Text('KM/H', style: AppTextStyles.headlineMd(color: AppColors.circuitOrange)),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildBottomStat('DISTANCE', distanceKm.toStringAsFixed(2), 'KM'),
                  Container(width: 1, height: 60, color: AppColors.glassBorder),
                  _buildBottomStat('DURATION', GeoUtils.formatDuration(durationMs), ''),
                  Container(width: 1, height: 60, color: AppColors.glassBorder),
                  _buildBottomStat('MAX', maxSpeed.toStringAsFixed(1), 'KM/H'),
                ],
              ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomStat(String label, String value, String unit) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value, style: AppTextStyles.headlineLg(color: Colors.white)),
            if (unit.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text(unit, style: AppTextStyles.statLabel(color: AppColors.onSurfaceVariant)),
            ],
          ],
        ),
      ],
    );
  }
}
