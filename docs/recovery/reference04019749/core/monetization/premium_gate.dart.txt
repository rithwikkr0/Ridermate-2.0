import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../router/app_router.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/glass_card.dart';
import 'revenuecat_controller.dart';

/// Convenient extension on [BuildContext] to query subscription status.
extension RevenueCatContextExtension on BuildContext {
  /// Reactive check for RiderMate Pro status.
  bool get isPro => watch<RevenueCatController>().isPro;

  /// One-time read for RiderMate Pro status.
  bool get isProRead => read<RevenueCatController>().isPro;
}

/// Reusable entitlement guard widget.
///
/// If the active customer has the `rider_pro` entitlement, renders [child].
/// If the user is on the free tier, renders a Kinetic Precision locked state
/// or custom [lockedBuilder] directing the user to `/pro`.
class PremiumGate extends StatelessWidget {
  const PremiumGate({
    super.key,
    required this.child,
    this.featureTitle = 'RiderMate Pro Feature',
    this.featureDescription =
        'Unlock advanced riding intelligence and deep vehicle analytics with RiderMate Pro.',
    this.lockedBuilder,
    this.showCompactCard = false,
  });

  /// The premium content unlocked for subscribed riders.
  final Widget child;

  /// Display title for the locked feature teaser.
  final String featureTitle;

  /// Display explanation for why this feature requires Pro.
  final String featureDescription;

  /// Optional custom widget to render when locked.
  final Widget Function(BuildContext context)? lockedBuilder;

  /// If true, renders a compact banner instead of a full-size section card.
  final bool showCompactCard;

  @override
  Widget build(BuildContext context) {
    final isPro = context.watch<RevenueCatController>().isPro;

    if (isPro) {
      return child;
    }

    if (lockedBuilder != null) {
      return lockedBuilder!(context);
    }

    if (showCompactCard) {
      return _buildCompactCard(context);
    }

    return _buildFullCard(context);
  }

  Widget _buildCompactCard(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.circuitOrange.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.workspace_premium_rounded,
              color: AppColors.circuitOrange,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  featureTitle,
                  style: AppTextStyles.bodyMd(color: Colors.white)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  'Included in RiderMate Pro',
                  style: AppTextStyles.caption(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.circuitOrange,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              minimumSize: const Size(0, 36),
            ),
            onPressed: () => context.push(AppRoutes.riderPro),
            child: const Text('Unlock', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildFullCard(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.circuitOrange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.circuitOrange.withValues(alpha: 0.3),
                  ),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: AppColors.circuitOrange,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.circuitOrange.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'RIDERMATE PRO',
                        style: TextStyle(
                          color: AppColors.circuitOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      featureTitle,
                      style: AppTextStyles.headlineSm(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            featureDescription,
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)
                .copyWith(height: 1.45),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.glassBorder),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: Colors.greenAccent, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'SOS & essential safety features are always 100% free.',
                    style: TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.bolt_rounded, size: 18),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.circuitOrange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => context.push(AppRoutes.riderPro),
              label: const Text(
                'Explore RiderMate Pro',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small pill badge indicating RiderMate Pro status or upsell.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key, this.isProOverride});

  final bool? isProOverride;

  @override
  Widget build(BuildContext context) {
    final isPro = isProOverride ?? context.watch<RevenueCatController>().isPro;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isPro
            ? AppColors.circuitOrange.withValues(alpha: 0.2)
            : Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isPro
              ? AppColors.circuitOrange.withValues(alpha: 0.6)
              : Colors.white24,
          width: 1,
        ),
      ),
      child: Text(
        isPro ? 'PRO' : 'UPGRADE',
        style: TextStyle(
          color: isPro ? AppColors.circuitOrange : AppColors.onSurfaceVariant,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}
