/// RevenueCat configuration for RiderMate 2.0.
///
/// Constants for subscription entitlements, default offering, and product identifiers.
/// The public Android SDK key is injected via `--dart-define=REVENUECAT_ANDROID_API_KEY=...`
/// at build or run time. Secrets must never be committed.
class RevenueCatConfig {
  RevenueCatConfig._();

  /// Public Android SDK API key injected via `--dart-define`.
  /// Never commit secrets or private keys.
  static const androidApiKey = String.fromEnvironment(
    'REVENUECAT_ANDROID_API_KEY',
    defaultValue: '',
  );

  /// Entitlement ID configured in RevenueCat dashboard.
  static const entitlementId = 'rider_pro';

  /// Default offering ID containing monthly and yearly packages.
  static const offeringId = 'default';

  /// Standard product identifiers
  static const monthlyProductId = 'ridermate_pro_monthly';
  static const yearlyProductId = 'ridermate_pro_yearly';

  /// Returns true if a non-empty API key is present in the environment.
  static bool get isConfigured => androidApiKey.trim().isNotEmpty;
}
