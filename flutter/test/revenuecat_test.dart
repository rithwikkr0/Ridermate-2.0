import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:ridermate/core/monetization/premium_gate.dart';
import 'package:ridermate/core/monetization/revenuecat_config.dart';
import 'package:ridermate/core/monetization/revenuecat_controller.dart';
import 'package:ridermate/core/monetization/revenuecat_service.dart';

/// Test double implementing [PurchasesAdapter] to isolate tests from the live RevenueCat SDK.
class FakePurchasesAdapter implements PurchasesAdapter {
  bool configured = false;
  String? configuredKey;
  LogLevel? logLevel;
  CustomerInfo? currentCustomerInfo;
  Offerings? currentOfferings;
  String? currentUserId;
  CustomerInfoUpdateListener? updateListener;
  PlatformException? purchaseException;
  PlatformException? restoreException;

  int configureCallCount = 0;
  int logInCallCount = 0;
  int logOutCallCount = 0;
  int purchaseCallCount = 0;
  int restoreCallCount = 0;

  @override
  Future<void> configure(PurchasesConfiguration configuration) async {
    configured = true;
    configuredKey = configuration.apiKey;
    configureCallCount++;
  }

  @override
  Future<void> setLogLevel(LogLevel level) async {
    logLevel = level;
  }

  @override
  Future<CustomerInfo> getCustomerInfo() async {
    return currentCustomerInfo ?? _createTestCustomerInfo(isPro: false);
  }

  @override
  Future<Offerings> getOfferings() async {
    return currentOfferings ?? const Offerings({});
  }

  @override
  Future<LogInResult> logIn(String appUserID) async {
    currentUserId = appUserID;
    logInCallCount++;
    return LogInResult(
      created: true,
      customerInfo: currentCustomerInfo ??
          _createTestCustomerInfo(isPro: false, userId: appUserID),
    );
  }

  @override
  Future<CustomerInfo> logOut() async {
    currentUserId = null;
    logOutCallCount++;
    currentCustomerInfo =
        _createTestCustomerInfo(isPro: false, userId: 'anonymous');
    return currentCustomerInfo!;
  }

  @override
  Future<PurchaseResult> purchase(PurchaseParams purchaseParams) async {
    purchaseCallCount++;
    if (purchaseException != null) {
      throw purchaseException!;
    }
    currentCustomerInfo = _createTestCustomerInfo(isPro: true);
    return PurchaseResult(
      currentCustomerInfo!,
      const StoreTransaction(
        'tx_test_1001',
        RevenueCatConfig.monthlyProductId,
        '2026-09-29T12:00:00Z',
      ),
    );
  }

  @override
  Future<CustomerInfo> restorePurchases() async {
    restoreCallCount++;
    if (restoreException != null) {
      throw restoreException!;
    }
    return currentCustomerInfo ?? _createTestCustomerInfo(isPro: false);
  }

  @override
  void addCustomerInfoUpdateListener(CustomerInfoUpdateListener listener) {
    updateListener = listener;
  }
}

CustomerInfo _createTestCustomerInfo({
  bool isPro = false,
  String userId = 'test_rider_01',
}) {
  final Map<String, dynamic> activeMap = {};
  final Map<String, dynamic> allMap = {};

  if (isPro) {
    final ent = {
      'identifier': RevenueCatConfig.entitlementId,
      'isActive': true,
      'willRenew': true,
      'latestPurchaseDate': '2026-09-29T12:00:00Z',
      'originalPurchaseDate': '2026-09-29T12:00:00Z',
      'productIdentifier': RevenueCatConfig.monthlyProductId,
      'isSandbox': true,
      'ownershipType': 'PURCHASED',
      'store': 'PLAY_STORE',
      'periodType': 'NORMAL',
    };
    activeMap[RevenueCatConfig.entitlementId] = ent;
    allMap[RevenueCatConfig.entitlementId] = ent;
  }

  return CustomerInfo.fromJson({
    'entitlements': {
      'all': allMap,
      'active': activeMap,
      'verification': 'NOT_REQUESTED',
    },
    'allPurchaseDates': {},
    'activeSubscriptions': isPro ? [RevenueCatConfig.monthlyProductId] : [],
    'allPurchasedProductIdentifiers':
        isPro ? [RevenueCatConfig.monthlyProductId] : [],
    'nonSubscriptionTransactions': [],
    'firstSeen': '2026-09-29T12:00:00Z',
    'originalAppUserId': userId,
    'allExpirationDates': {},
    'requestDate': '2026-09-29T12:00:00Z',
    'latestExpirationDate': isPro ? '2026-10-29T12:00:00Z' : null,
    'managementURL': 'https://play.google.com/store/account/subscriptions',
    'subscriptionsByProductIdentifier': {},
  });
}

Offerings _createTestOfferings() {
  const context = PresentedOfferingContext(RevenueCatConfig.offeringId, null, null);
  const monthlyProduct = StoreProduct(
    RevenueCatConfig.monthlyProductId,
    'Monthly Pro Subscription',
    'RiderMate Pro Monthly',
    199.0,
    '₹199.00',
    'INR',
  );
  const yearlyProduct = StoreProduct(
    RevenueCatConfig.yearlyProductId,
    'Yearly Pro Subscription',
    'RiderMate Pro Annual',
    1999.0,
    '₹1,999.00',
    'INR',
  );

  const monthlyPkg = Package(
    'pkg_monthly',
    PackageType.monthly,
    monthlyProduct,
    context,
  );
  const yearlyPkg = Package(
    'pkg_annual',
    PackageType.annual,
    yearlyProduct,
    context,
  );

  const offering = Offering(
    RevenueCatConfig.offeringId,
    'Default Offering',
    {},
    [monthlyPkg, yearlyPkg],
    monthly: monthlyPkg,
    annual: yearlyPkg,
  );

  return const Offerings({RevenueCatConfig.offeringId: offering}, current: offering);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 17 — RevenueCat Production Verification Suite', () {
    late FakePurchasesAdapter adapter;
    late RevenueCatService service;
    late RevenueCatController controller;

    setUp(() {
      adapter = FakePurchasesAdapter();
      service = RevenueCatService(adapter: adapter);
      controller = RevenueCatController(service);
    });

    test('1. RevenueCat configuration missing: handles gracefully without crashing', () async {
      await service.initialize(apiKey: '');
      expect(service.isConfigured, isFalse);
      expect(adapter.configureCallCount, 0);

      await controller.initialize();
      expect(controller.isConfigured, isFalse);
      expect(controller.isPro, isFalse);
      expect(controller.error, isNull);
    });

    test('2. RevenueCat service initialization: succeeds with valid API key', () async {
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: false);
      adapter.currentOfferings = _createTestOfferings();

      await service.initialize(apiKey: 'goog_test_key_abc123');
      expect(service.isConfigured, isTrue);
      expect(adapter.configureCallCount, 1);
      expect(adapter.configuredKey, 'goog_test_key_abc123');
      expect(service.offerings, isNotNull);
      expect(service.availablePackages.length, 2);
    });

    test('3. Entitlement false: isPro evaluates to false when rider_pro is absent', () async {
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: false);
      await service.initialize(apiKey: 'goog_test_key_abc123');

      expect(service.isPro, isFalse);
      expect(controller.isPro, isFalse);
    });

    test('4. Entitlement true: isPro evaluates to true when rider_pro is active', () async {
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: true);
      await service.initialize(apiKey: 'goog_test_key_abc123');

      expect(service.isPro, isTrue);
      expect(controller.isPro, isTrue);
    });

    test('5. Package rendering: dynamic monthly and annual package extraction', () async {
      adapter.currentOfferings = _createTestOfferings();
      await service.initialize(apiKey: 'goog_test_key_abc123');

      expect(controller.packages.length, 2);
      expect(controller.monthlyPackage, isNotNull);
      expect(controller.monthlyPackage!.storeProduct.identifier, RevenueCatConfig.monthlyProductId);
      expect(controller.monthlyPackage!.storeProduct.priceString, '₹199.00');

      expect(controller.annualPackage, isNotNull);
      expect(controller.annualPackage!.storeProduct.identifier, RevenueCatConfig.yearlyProductId);
      expect(controller.annualPackage!.storeProduct.priceString, '₹1,999.00');
    });

    test('6. Purchase state: completes purchase and activates rider_pro', () async {
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: false);
      adapter.currentOfferings = _createTestOfferings();
      await service.initialize(apiKey: 'goog_test_key_abc123');

      final packageToBuy = controller.monthlyPackage!;
      final success = await controller.purchase(packageToBuy);

      expect(success, isTrue);
      expect(controller.isPro, isTrue);
      expect(controller.successMessage, 'Welcome to RiderMate Pro!');
      expect(controller.error, isNull);
      expect(adapter.purchaseCallCount, 1);
    });

    test('7. Restore state: restores active entitlement with clear messaging', () async {
      // First restore when active
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: true);
      await service.initialize(apiKey: 'goog_test_key_abc123');

      final restored = await controller.restore();
      expect(restored, isTrue);
      expect(controller.isPro, isTrue);
      expect(controller.successMessage, contains('successfully restored'));

      // Second restore when free / not active
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: false);
      await controller.refresh();
      final restoredFree = await controller.restore();
      expect(restoredFree, isFalse);
      expect(controller.isPro, isFalse);
      expect(controller.successMessage, contains('No active RiderMate Pro'));
    });

    test('8. Logout state: resets entitlement and logs out customer', () async {
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: true, userId: 'rider_a');
      await service.initialize(apiKey: 'goog_test_key_abc123');
      expect(controller.isPro, isTrue);

      await controller.logout();
      expect(adapter.logOutCallCount, 1);
      expect(controller.isPro, isFalse);
    });

    test('9. User identity isolation: User A entitlement never leaks to User B', () async {
      await service.initialize(apiKey: 'goog_test_key_abc123');

      // User A logs in with active subscription
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: true, userId: 'user_A');
      await controller.identify('user_A');
      expect(adapter.currentUserId, 'user_A');
      expect(controller.isPro, isTrue);

      // User A logs out
      await controller.logout();
      expect(controller.isPro, isFalse);

      // User B logs in without subscription
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: false, userId: 'user_B');
      await controller.identify('user_B');
      expect(adapter.currentUserId, 'user_B');
      expect(controller.isPro, isFalse);
    });

    test('10. Missing offerings: handles empty catalog without crashing', () async {
      adapter.currentOfferings = const Offerings({});
      await service.initialize(apiKey: 'goog_test_key_abc123');

      expect(controller.packages, isEmpty);
      expect(controller.monthlyPackage, isNull);
      expect(controller.annualPackage, isNull);
    });

    test('11. Purchase error handling: translates technical exceptions into friendly guidance', () async {
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: false);
      adapter.currentOfferings = _createTestOfferings();
      await service.initialize(apiKey: 'goog_test_key_abc123');
      final pkg = controller.packages.first;

      // 1. User cancellation
      adapter.purchaseException = PlatformException(
        code: '${PurchasesErrorCode.purchaseCancelledError.index}',
        message: 'User cancelled transaction',
      );
      var result = await controller.purchase(pkg);
      expect(result, isFalse);
      expect(controller.error, 'Purchase cancelled.');

      // 2. Network error
      adapter.purchaseException = PlatformException(
        code: '${PurchasesErrorCode.networkError.index}',
        message: 'No internet connection',
      );
      result = await controller.purchase(pkg);
      expect(result, isFalse);
      expect(controller.error, contains('Network connection issue'));

      // 3. Store problem
      adapter.purchaseException = PlatformException(
        code: '${PurchasesErrorCode.storeProblemError.index}',
        message: 'Billing service disconnected',
      );
      result = await controller.purchase(pkg);
      expect(result, isFalse);
      expect(controller.error, contains('Unable to connect to Google Play'));

      // 4. Already purchased
      adapter.purchaseException = PlatformException(
        code: '${PurchasesErrorCode.productAlreadyPurchasedError.index}',
        message: 'Product already owned',
      );
      result = await controller.purchase(pkg);
      expect(result, isFalse);
      expect(controller.error, contains('You already own this subscription'));
    });

    testWidgets('12. PremiumGate widget: gates locked feature and renders unlocked child', (tester) async {
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: false);
      await service.initialize(apiKey: 'goog_test_key_abc123');

      await tester.pumpWidget(
        MaterialApp(
          home: ChangeNotifierProvider<RevenueCatController>.value(
            value: controller,
            child: const Scaffold(
              body: PremiumGate(
                featureTitle: 'Telemetry Heatmap',
                child: Text('UNLOCKED_PREMIUM_TELEMETRY'),
              ),
            ),
          ),
        ),
      );

      // Free user sees lock card with title and unlock button
      expect(find.text('UNLOCKED_PREMIUM_TELEMETRY'), findsNothing);
      expect(find.text('Telemetry Heatmap'), findsOneWidget);
      expect(find.text('RIDERMATE PRO'), findsOneWidget);
      expect(find.text('Explore RiderMate Pro'), findsOneWidget);
      expect(find.textContaining('SOS & essential safety'), findsOneWidget);

      // Upgrade to Pro
      adapter.currentCustomerInfo = _createTestCustomerInfo(isPro: true);
      await controller.refresh();
      await tester.pumpAndSettle();

      // Pro user sees actual feature
      expect(find.text('UNLOCKED_PREMIUM_TELEMETRY'), findsOneWidget);
      expect(find.text('Explore RiderMate Pro'), findsNothing);
    });
  });
}
