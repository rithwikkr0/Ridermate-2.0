import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

class RiderProScreen extends StatelessWidget {
  const RiderProScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.surfaceDark,
    appBar: AppBar(title: const Text('RiderMate Pro')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildHeader(),
        const SizedBox(height: 20),
        _buildSafetyGuaranteeCard(),
        const SizedBox(height: 20),
        const Text(
          'Plan preview · subscriptions unavailable in this build',
          style: TextStyle(color: Colors.orange),
        ),
        const SizedBox(height: 12),
        _buildFeaturesCard(),
        const SizedBox(height: 20),
        TextButton(
          onPressed: () => context.push(AppRoutes.terms),
          child: const Text('Terms'),
        ),
        TextButton(
          onPressed: () => context.push(AppRoutes.privacyPolicy),
          child: const Text('Privacy policy'),
        ),
      ],
    ),
  );
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.circuitOrange.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.circuitOrange.withValues(alpha: 0.4),
                ),
              ),
              child: const Icon(
                Icons.workspace_premium_rounded,
                color: AppColors.circuitOrange,
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.circuitOrange.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'KINETIC PRECISION SUBSCRIPTION',
                style: TextStyle(
                  color: AppColors.circuitOrange,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Ride smarter. Keep safety free.',
          style: AppTextStyles.headlineLg(
            color: Colors.white,
          ).copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Unlock deep rider telemetry, predictive AI insights, and vehicle intelligence while keeping all essential ride safety free for everyone.',
          style: AppTextStyles.bodyMd(
            color: AppColors.onSurfaceVariant,
          ).copyWith(height: 1.45),
        ),
      ],
    );
  }

  Widget _buildSafetyGuaranteeCard() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.greenAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.shield_outlined,
              color: Colors.greenAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Safety Is Never Paywalled',
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'SOS countdown, crash detection, emergency contacts, and live route tracking remain 100% free and unconstrained for every rider.',
                  style: AppTextStyles.caption(
                    color: Colors.white70,
                  ).copyWith(height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesCard() {
    const proFeatures = [
      (
        'Advanced ride analytics',
        'Deep cornering telemetry, lean angles, pace distributions & split timings',
      ),
      (
        'AI ride insights',
        'Personalized coaching feedback, riding fatigue detection & acceleration efficiency',
      ),
      (
        'Advanced vehicle intelligence',
        'Predictive maintenance scheduling, tire life estimates & component alerts',
      ),
      (
        'Long-term rider trends',
        'Multi-month performance trajectories, personal records & elevation archives',
      ),
      (
        'Enhanced cloud features',
        'Seamless cross-device live sync, encrypted cloud backup & telemetry exports',
      ),
    ];

    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              'PRO PILOT FEATURES',
              style: AppTextStyles.labelCapsSm(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          ...proFeatures.map(
            (feat) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.circuitOrange.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 14,
                      color: AppColors.circuitOrange,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          feat.$1,
                          style: AppTextStyles.bodyMd(
                            color: Colors.white,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          feat.$2,
                          style: AppTextStyles.caption(
                            color: AppColors.onSurfaceVariant,
                          ).copyWith(height: 1.3),
                        ),
                      ],
                    ),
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
