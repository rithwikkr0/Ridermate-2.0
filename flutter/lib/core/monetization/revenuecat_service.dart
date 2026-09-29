import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'revenuecat_config.dart';

/// Abstraction adapter over RevenueCat's [Purchases] static API.
/// Enables mock-free unit testing and deterministic verification.
abstract class PurchasesAdapter {
  Future<void> configure(PurchasesConfiguration configuration);
  Future<void> setLogLevel(LogLevel level);
  Future<CustomerInfo> getCustomerInfo();
  Future<Offerings> getOfferings();
  Future<LogInResult> logIn(String appUserID);
  Future<CustomerInfo> logOut();
  Future<PurchaseResult> purchase(PurchaseParams purchaseParams);
  Future<CustomerInfo> restorePurchases();
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener);
}

/// Production implementation forwarding to the official RevenueCat [Purchases] SDK.
class DefaultPurchasesAdapter implements PurchasesAdapter {
  const DefaultPurchasesAdapter();

  @override
  Future<void> configure(PurchasesConfiguration configuration) =>
      Purchases.configure(configuration);

  @override
  Future<void> setLogLevel(LogLevel level) => Purchases.setLogLevel(level);

  @override
  Future<CustomerInfo> getCustomerInfo() => Purchases.getCustomerInfo();

  @override
  Future<Offerings> getOfferings() => Purchases.getOfferings();

  @override
  Future<LogInResult> logIn(String appUserID) => Purchases.logIn(appUserID);

  @override
  Future<CustomerInfo> logOut() => Purchases.logOut();

  @override
  Future<PurchaseResult> purchase(PurchaseParams purchaseParams) =>
      Purchases.purchase(purchaseParams);

  @override
  Future<CustomerInfo> restorePurchases() => Purchases.restorePurchases();

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) =>
      Purchases.addCustomerInfoUpdateListener(listener);
}

/// RiderMate 2.0 — Production RevenueCat Service.
///
/// Single authority for in-app purchases, subscription state, and customer entitlement.
/// RevenueCat is the single source of truth for the `rider_pro` entitlement.
class RevenueCatService {
  RevenueCatService({PurchasesAdapter? adapter})
      : _adapter = adapter ?? const DefaultPurchasesAdapter();

  static final RevenueCatService instance = RevenueCatService();

  final PurchasesAdapter _adapter;

  bool _configured = false;
  CustomerInfo? _customerInfo;
  Offerings? _offerings;

  CustomerInfo? get customerInfo => _customerInfo;
  Offerings? get offerings => _offerings;
  bool get isConfigured => _configured;

  /// Source of truth for premium entitlement access.
  /// True strictly when the active customer info contains the `rider_pro` entitlement.
  bool get isPro =>
      _customerInfo?.entitlements.active.containsKey(
        RevenueCatConfig.entitlementId,
      ) ==
      true;

  /// Dynamically available packages in the current or default offering.
  List<Package> get availablePackages {
    final current = _offerings?.current?.availablePackages;
    if (current != null && current.isNotEmpty) return current;
    final defaultOffering = _offerings?.all[RevenueCatConfig.offeringId]?.availablePackages;
    if (defaultOffering != null && defaultOffering.isNotEmpty) return defaultOffering;
    return const <Package>[];
  }

  /// Package corresponding to Monthly subscription if configured.
  Package? get monthlyPackage {
    for (final pkg in availablePackages) {
      if (pkg.packageType == PackageType.monthly ||
          pkg.storeProduct.identifier == RevenueCatConfig.monthlyProductId) {
        return pkg;
      }
    }
    return null;
  }

  /// Package corresponding to Annual subscription if configured.
  Package? get annualPackage {
    for (final pkg in availablePackages) {
      if (pkg.packageType == PackageType.annual ||
          pkg.storeProduct.identifier == RevenueCatConfig.yearlyProductId) {
        return pkg;
      }
    }
    return null;
  }

  /// Initializes RevenueCat with the public Android SDK key.
  /// Never throws or crashes the app if the key is missing or invalid.
  Future<void> initialize({String? apiKey}) async {
    if (_configured) return;
    final key = (apiKey ?? RevenueCatConfig.androidApiKey).trim();
    if (key.isEmpty) {
      debugPrint('RevenueCat: missing Android public SDK key. Subscriptions disabled.');
      return;
    }

    try {
      if (kDebugMode) {
        await _adapter.setLogLevel(LogLevel.debug);
      }
      await _adapter.configure(PurchasesConfiguration(key));
      _adapter.addCustomerInfoUpdateListener((info) {
        _customerInfo = info;
      });
      _configured = true;
      await refresh();
    } catch (e) {
      debugPrint('RevenueCat initialization failed: $e');
      _configured = false;
    }
  }

  /// Binds RevenueCat customer identity to the authenticated RiderMate user ID.
  Future<void> identify(String userId) async {
    if (!_configured || userId.isEmpty || userId == 'user_guest') return;
    try {
      final result = await _adapter.logIn(userId);
      _customerInfo = result.customerInfo;
      await refreshOfferings();
    } catch (e) {
      debugPrint('RevenueCat identify failed for user $userId: $e');
    }
  }

  /// Resets customer state when the user logs out of RiderMate.
  /// Ensures entitlement isolation between different users.
  Future<void> logout() async {
    if (!_configured) {
      _customerInfo = null;
      return;
    }
    try {
      _customerInfo = await _adapter.logOut();
    } catch (e) {
      debugPrint('RevenueCat logout failed: $e');
      _customerInfo = null;
    }
  }

  /// Refreshes latest CustomerInfo and offerings from RevenueCat.
  Future<void> refresh() async {
    if (!_configured) return;
    try {
      _customerInfo = await _adapter.getCustomerInfo();
      await refreshOfferings();
    } catch (e) {
      debugPrint('RevenueCat refresh failed: $e');
    }
  }

  /// Refreshes current offerings catalog from RevenueCat.
  Future<void> refreshOfferings() async {
    if (!_configured) return;
    try {
      _offerings = await _adapter.getOfferings();
    } catch (e) {
      debugPrint('RevenueCat offerings fetch failed: $e');
    }
  }

  /// Purchases the specified package via RevenueCat.
  /// Returns updated [CustomerInfo] upon success, or throws on failure.
  Future<CustomerInfo?> purchase(Package package) async {
    if (!_configured) return null;
    final result = await _adapter.purchase(PurchaseParams.package(package));
    _customerInfo = result.customerInfo;
    return _customerInfo;
  }

  /// Restores historical purchases for the current user.
  Future<CustomerInfo?> restorePurchases() async {
    if (!_configured) return null;
    _customerInfo = await _adapter.restorePurchases();
    return _customerInfo;
  }

  @visibleForTesting
  void setCustomerInfoForTesting(CustomerInfo? info) {
    _customerInfo = info;
  }

  @visibleForTesting
  void setOfferingsForTesting(Offerings? offerings) {
    _offerings = offerings;
  }

  @visibleForTesting
  void setConfiguredForTesting(bool configured) {
    _configured = configured;
  }
}
