import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'revenuecat_service.dart';

/// Presentation state controller managing RevenueCat purchases, offerings, and premium entitlement.
///
/// Follows RiderMate 2.0 Provider architecture and guarantees:
/// 1. Entitlement is verified against RevenueCat (`rider_pro`).
/// 2. User-friendly error messages with raw exception hiding.
/// 3. Clear loading and empty offering states.
class RevenueCatController extends ChangeNotifier {
  RevenueCatController(this.service);

  final RevenueCatService service;

  bool _loading = false;
  String? _error;
  String? _successMessage;

  bool get loading => _loading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  bool get isPro => service.isPro;
  bool get isConfigured => service.isConfigured;
  CustomerInfo? get customerInfo => service.customerInfo;
  Offerings? get offerings => service.offerings;
  List<Package> get packages => service.availablePackages;
  Package? get monthlyPackage => service.monthlyPackage;
  Package? get annualPackage => service.annualPackage;

  /// Initializes RevenueCat and loads subscription offerings.
  Future<void> initialize() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await service.initialize();
    } catch (e, st) {
      debugPrint('RevenueCatController.initialize error: $e\n$st');
      _error = 'Unable to initialize subscription services.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Identifies the customer using the authenticated RiderMate user ID.
  Future<void> identify(String userId) async {
    _error = null;
    try {
      await service.identify(userId);
    } catch (e, st) {
      debugPrint('RevenueCatController.identify error: $e\n$st');
    } finally {
      notifyListeners();
    }
  }

  /// Logs out the RevenueCat customer and resets local entitlement cache.
  Future<void> logout() async {
    _error = null;
    _successMessage = null;
    try {
      await service.logout();
    } catch (e, st) {
      debugPrint('RevenueCatController.logout error: $e\n$st');
    } finally {
      notifyListeners();
    }
  }

  /// Refreshes subscription customer info and offerings.
  Future<void> refresh() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await service.refresh();
    } catch (e, st) {
      debugPrint('RevenueCatController.refresh error: $e\n$st');
      _error = 'Unable to refresh subscription information.';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Purchases a package dynamically provided by the current RevenueCat offering.
  /// Translates store and network exceptions into friendly human messages.
  Future<bool> purchase(Package package) async {
    _loading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      final info = await service.purchase(package);
      if (info != null && service.isPro) {
        _successMessage = 'Welcome to RiderMate Pro!';
        return true;
      }
      return false;
    } on PlatformException catch (e) {
      debugPrint('RevenueCat purchase PlatformException: code=${e.code}, msg=${e.message}');
      final code = PurchasesErrorHelper.getErrorCode(e);
      _error = _mapErrorCodeToMessage(code);
      return false;
    } catch (e, st) {
      debugPrint('RevenueCatController.purchase general error: $e\n$st');
      _error = 'Unable to complete purchase. Please try again.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Restores prior purchases for the active Google account.
  Future<bool> restore() async {
    _loading = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      await service.restorePurchases();
      if (service.isPro) {
        _successMessage = 'RiderMate Pro subscription successfully restored!';
        return true;
      } else {
        _successMessage = 'No active RiderMate Pro subscription found for this account.';
        return false;
      }
    } on PlatformException catch (e) {
      debugPrint('RevenueCat restore PlatformException: code=${e.code}, msg=${e.message}');
      final code = PurchasesErrorHelper.getErrorCode(e);
      _error = _mapErrorCodeToMessage(code);
      return false;
    } catch (e, st) {
      debugPrint('RevenueCatController.restore general error: $e\n$st');
      _error = 'Unable to restore purchases at this time.';
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Clears transient status banners and error notifications.
  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  /// Maps technical RevenueCat error codes into clear user-facing guidance.
  static String _mapErrorCodeToMessage(PurchasesErrorCode code) {
    switch (code) {
      case PurchasesErrorCode.purchaseCancelledError:
        return 'Purchase cancelled.';
      case PurchasesErrorCode.networkError:
      case PurchasesErrorCode.offlineConnectionError:
        return 'Network connection issue. Please check your internet and try again.';
      case PurchasesErrorCode.storeProblemError:
        return 'Unable to connect to Google Play. Please try again later.';
      case PurchasesErrorCode.purchaseNotAllowedError:
      case PurchasesErrorCode.insufficientPermissionsError:
        return 'In-app purchases are not allowed on this device or account.';
      case PurchasesErrorCode.productAlreadyPurchasedError:
        return 'You already own this subscription. Tap "Restore Purchases".';
      case PurchasesErrorCode.productNotAvailableForPurchaseError:
        return 'Selected subscription package is currently unavailable.';
      case PurchasesErrorCode.paymentPendingError:
        return 'Payment is pending approval from your payment provider.';
      case PurchasesErrorCode.configurationError:
      case PurchasesErrorCode.invalidCredentialsError:
        return 'Subscription configuration issue. Please contact support.';
      default:
        return 'Your purchase could not be completed. Please try again.';
    }
  }
}
