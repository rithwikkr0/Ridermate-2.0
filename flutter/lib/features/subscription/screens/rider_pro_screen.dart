import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/monetization/revenuecat_controller.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/glass_card.dart';

/// RiderMate Pro Screen (/pro)
///
/// Implements the Kinetic Precision design system for subscription management.
/// Source of truth: RevenueCat entitlement `rider_pro`.
/// Safety Guarantee: Essential safety, SOS, and crash features are never paywalled.
class RiderProScreen extends StatefulWidget {
  const RiderProScreen({super.key});

  @override
  State<RiderProScreen> createState() => _RiderProScreenState();
}

class _RiderProScreenState extends State<RiderProScreen> {
  Package? _selectedPackage;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RevenueCatController>();
    final packages = controller.packages;

    // Automatically select annual (or first package) if not set
    if (_selectedPackage == null && packages.isNotEmpty) {
      _selectedPackage = controller.annualPackage ?? packages.first;
    } else if (_selectedPackage != null && !packages.contains(_selectedPackage)) {
      _selectedPackage = controller.annualPackage ?? (packages.isNotEmpty ? packages.first : null);
    }

    return Scaffold(
      backgroundColor: AppColors.surfaceContainerLowest,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.onSurface),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.profile);
            }
          },
        ),
        title: Text(
          'RiderMate Pro',
          style: AppTextStyles.headlineMd(color: AppColors.onSurface),
        ),
      ),
      body: Stack(
        children: [
          // Background ambient orange glow
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 340,
              height: 340,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x26FF6B00), Colors.transparent],
                  stops: [0.0, 0.7],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.marginMobile,
                AppSpacing.md,
                AppSpacing.marginMobile,
                AppSpacing.xxl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: AppSpacing.md),
                  _buildSafetyGuaranteeCard(),
                  const SizedBox(height: AppSpacing.lg),
                  _buildFeaturesCard(),
                  const SizedBox(height: AppSpacing.lg),

                  // Feedback banners
                  if (controller.error != null) ...[
                    _buildFeedbackBanner(
                      text: controller.error!,
                      isError: true,
                      onDismiss: controller.clearMessages,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  if (controller.successMessage != null) ...[
                    _buildFeedbackBanner(
                      text: controller.successMessage!,
                      isError: false,
                      onDismiss: controller.clearMessages,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  if (controller.isPro)
                    _buildActiveProCard(controller)
                  else if (!controller.isConfigured)
                    _buildUnconfiguredCard()
                  else if (controller.loading && packages.isEmpty)
                    _buildLoadingCard()
                  else if (packages.isEmpty)
                    _buildNoOfferingsCard(controller)
                  else
                    _buildPurchaseSection(controller, packages),

                  const SizedBox(height: AppSpacing.xl),
                  _buildLegalFooter(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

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
          style: AppTextStyles.headlineLg(color: Colors.white)
              .copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Unlock deep rider telemetry, predictive AI insights, and vehicle intelligence while keeping all essential ride safety free for everyone.',
          style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)
              .copyWith(height: 1.45),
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
        border: Border.all(
          color: Colors.greenAccent.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(Icons.shield_outlined, color: Colors.greenAccent, size: 20),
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
                  style: AppTextStyles.caption(color: Colors.white70)
                      .copyWith(height: 1.35),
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
              style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant),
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
                          style: AppTextStyles.bodyMd(color: Colors.white)
                              .copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          feat.$2,
                          style: AppTextStyles.caption(color: AppColors.onSurfaceVariant)
                              .copyWith(height: 1.3),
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

  Widget _buildActiveProCard(RevenueCatController controller) {
    final expirationDate = controller.customerInfo?.latestExpirationDate;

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
                  color: AppColors.circuitOrange.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.verified_rounded,
                  color: AppColors.circuitOrange,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RiderMate Pro is Active',
                      style: AppTextStyles.headlineSm(color: Colors.white),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Premium pilot access enabled',
                      style: AppTextStyles.caption(color: AppColors.circuitOrange),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Your account has full access to advanced ride analytics, vehicle intelligence, and long-term trends.',
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)
                .copyWith(height: 1.4),
          ),
          if (expirationDate != null && expirationDate.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Next renewal / expiration: $expirationDate',
              style: AppTextStyles.caption(color: Colors.white70),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.manage_accounts_rounded, size: 18),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.glassBorderHigh),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _openSubscriptionManagement,
                  label: const Text('Manage'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.glassBorderHigh),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: controller.loading ? null : () => controller.restore(),
                  label: const Text('Restore'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUnconfiguredCard() {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: Colors.amberAccent, size: 24),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Subscriptions Unavailable',
                style: AppTextStyles.headlineSm(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'RevenueCat public key is not configured for this build. RiderMate core features, navigation, and emergency safety remain fully functional offline.',
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)
                .copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.black45,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Text(
              'Run with:\n--dart-define=REVENUECAT_ANDROID_API_KEY=YOUR_KEY',
              style: TextStyle(
                color: Colors.white70,
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return const GlassCard(
      padding: EdgeInsets.all(AppSpacing.xl),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(color: AppColors.circuitOrange),
            SizedBox(height: AppSpacing.md),
            Text(
              'Connecting to subscription store...',
              style: TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoOfferingsCard(RevenueCatController controller) {
    return GlassCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cloud_off_rounded, color: Colors.orangeAccent, size: 24),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'No Packages Available',
                style: AppTextStyles.headlineSm(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Unable to load the current subscription packages from the store. Please ensure network connectivity.',
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)
                .copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh_rounded, size: 18),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.circuitOrange,
                  foregroundColor: Colors.white,
                ),
                onPressed: controller.loading ? null : () => controller.refresh(),
                label: const Text('Retry'),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton(
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
                onPressed: controller.loading ? null : () => controller.restore(),
                child: const Text('Restore Purchases'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseSection(
    RevenueCatController controller,
    List<Package> packages,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            'SELECT MEMBERSHIP TIER',
            style: AppTextStyles.labelCapsSm(color: AppColors.onSurfaceVariant),
          ),
        ),
        ...packages.map((pkg) {
          final isSelected = _selectedPackage == pkg;
          final isAnnual = pkg.packageType == PackageType.annual ||
              pkg.storeProduct.identifier.contains('yearly') ||
              pkg.storeProduct.identifier.contains('annual');

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedPackage = pkg;
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.circuitOrange.withValues(alpha: 0.12)
                      : AppColors.surfaceContainerHigh.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.circuitOrange
                        : AppColors.glassBorder,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isSelected
                          ? AppColors.circuitOrange
                          : AppColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                pkg.storeProduct.title,
                                style: AppTextStyles.bodyMd(color: Colors.white)
                                    .copyWith(fontWeight: FontWeight.bold),
                              ),
                              if (isAnnual) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.circuitOrange,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'POPULAR',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          if (pkg.storeProduct.description.isNotEmpty)
                            Text(
                              pkg.storeProduct.description,
                              style: AppTextStyles.caption(
                                  color: AppColors.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      pkg.storeProduct.priceString,
                      style: AppTextStyles.headlineSm(
                        color: isSelected
                            ? AppColors.circuitOrange
                            : Colors.white,
                      ).copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.circuitOrange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: (_selectedPackage == null || controller.loading)
                ? null
                : () async {
                    await controller.purchase(_selectedPackage!);
                  },
            child: controller.loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    _selectedPackage != null
                        ? 'Unlock ${_selectedPackage!.storeProduct.title} • ${_selectedPackage!.storeProduct.priceString}'
                        : 'Select a Package',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Center(
          child: TextButton(
            onPressed: controller.loading ? null : () => controller.restore(),
            child: const Text(
              'Restore Purchases',
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackBanner({
    required String text,
    required bool isError,
    required VoidCallback onDismiss,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isError
            ? Colors.redAccent.withValues(alpha: 0.15)
            : AppColors.circuitOrange.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isError
              ? Colors.redAccent.withValues(alpha: 0.4)
              : AppColors.circuitOrange.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
            color: isError ? Colors.redAccent : AppColors.circuitOrange,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: isError ? Colors.redAccent : Colors.white,
                fontSize: 13,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 16, color: Colors.white54),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }

  Widget _buildLegalFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () => context.push(AppRoutes.terms),
              child: const Text('Terms of Service', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ),
            const Text('•', style: TextStyle(color: Colors.white30)),
            TextButton(
              onPressed: () => context.push(AppRoutes.privacyPolicy),
              child: const Text('Privacy Policy', style: TextStyle(color: Colors.white54, fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Subscriptions renew automatically unless cancelled at least 24 hours before the end of the billing period via Google Play Store.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.3),
        ),
      ],
    );
  }

  Future<void> _openSubscriptionManagement() async {
    final controller = context.read<RevenueCatController>();
    final url = controller.customerInfo?.managementURL ??
        'https://play.google.com/store/account/subscriptions';
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }
}
