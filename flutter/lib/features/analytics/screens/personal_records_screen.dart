import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/utils/geo_utils.dart';
import '../../rides/controllers/ride_controller.dart';
import '../../rides/models/ride_engine_model.dart';

class PersonalRecordsScreen extends StatelessWidget {
  const PersonalRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final completed = context
        .watch<RideController>()
        .rides
        .where((r) => r.status == RideStatus.completed)
        .toList();

    final records = <(String, String, String, IconData, String)>[];
    if (completed.isNotEmpty) {
      final longest = completed.reduce((a, b) => a.distanceKm >= b.distanceKm ? a : b);
      final fastestAvg = completed.reduce((a, b) => a.averageSpeedKmh >= b.averageSpeedKmh ? a : b);
      final maxTop = completed.reduce((a, b) => a.maxSpeedKmh >= b.maxSpeedKmh ? a : b);
      final longestDur = completed.reduce((a, b) => a.duration >= b.duration ? a : b);

      records.addAll([
        ('Longest Ride', longest.distanceKm.toStringAsFixed(2), 'km', Icons.route_rounded, longest.title),
        ('Fastest Avg Speed', fastestAvg.averageSpeedKmh.toStringAsFixed(1), 'km/h', Icons.speed_rounded, fastestAvg.title),
        ('Max Top Speed', maxTop.maxSpeedKmh.toStringAsFixed(1), 'km/h', Icons.bolt_rounded, maxTop.title),
        ('Longest Duration', GeoUtils.formatDuration(longestDur.duration.inMilliseconds), '', Icons.timer_rounded, longestDur.title),
      ]);
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.5, 0.3),
                radius: 1.1,
                colors: [Color(0x0DFF6B00), Colors.transparent],
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.marginMobile, AppSpacing.md, AppSpacing.marginMobile, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, color: AppColors.onSurface),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text('Personal Records', style: AppTextStyles.headlineLg(color: AppColors.onSurface)),
                    ],
                  ).animate().fadeIn(),
                  const SizedBox(height: AppSpacing.md),
                  GlassCard(
                    elevated: true,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD700), size: 32),
                        const SizedBox(width: AppSpacing.md),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              records.isEmpty
                                  ? 'No records yet'
                                  : '${records.length} Personal Records',
                              style: AppTextStyles.headlineSm(color: AppColors.onSurface),
                            ),
                            Text(
                              records.isEmpty
                                  ? 'COMPLETE A RIDE TO SET YOUR BASELINE'
                                  : 'COMPUTED FROM ${completed.length} SAVED RIDES',
                              style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: AppSpacing.lg),
                  if (records.isEmpty)
                    GlassCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Text(
                        'Personal records are calculated only from your real completed rides.',
                        style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                      ),
                    )
                  else
                    ...records.asMap().entries.map((e) {
                      final r = e.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: GlassCard(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(r.$4, color: Colors.white, size: 22),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(r.$1, style: AppTextStyles.statLabel(color: AppColors.onSurface)),
                                    Text(r.$5, style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                              RichText(
                                text: TextSpan(
                                  text: r.$2,
                                  style: AppTextStyles.displayStatSm(color: AppColors.circuitOrange),
                                  children: [
                                    if (r.$3.isNotEmpty)
                                      TextSpan(
                                        text: ' ${r.$3}',
                                        style: AppTextStyles.labelCaps(color: AppColors.onSurfaceVariant),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: Duration(milliseconds: 120 + e.key * 40)),
                      );
                    }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
