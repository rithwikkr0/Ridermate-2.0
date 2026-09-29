# RiderMate 2.0 — RevenueCat & Shipaton Production Setup Guide

## 1. Branch Strategy

All RevenueCat monetization features, testing adapters, UI screens, and gates are strictly confined to:

```text
feature/revenuecat
```

The stable `main` branch remains untouched and pristine until full review and validation.

---

## 2. RevenueCat Configuration & Dashboard Setup

### Application Identification
- **App Name:** RiderMate 2.0
- **Package Name (Android):** `com.ridermate.ridermate`
- **Bundle Identifier (iOS):** `com.ridermate.ridermate`

### Project Entitlements & Offerings
To ensure seamless compatibility with RiderMate's monetization subsystem:

1. **Entitlements:**
   - **Identifier:** `rider_pro`
   - **Description:** Unlocks advanced telemetry, AI ride intelligence, long-term trends, and cloud synchronization.

2. **Offerings:**
   - **Identifier:** `default` (Set as Current Offering)
   - **Description:** Default subscription offering presented on the `/pro` paywall.

3. **Products:**
   | Product Identifier | Duration | Type | Attached Entitlement | Package Type |
   | :--- | :--- | :--- | :--- | :--- |
   | `ridermate_pro_monthly` | 1 Month | Auto-renewing subscription | `rider_pro` | `$rc_monthly` |
   | `ridermate_pro_yearly` | 1 Year | Auto-renewing subscription | `rider_pro` | `$rc_annual` |

### RevenueCat Test Store (For Shipaton / Next Gen Testing)
During development and hackathon evaluations, the RevenueCat Test Store can be utilized for zero-friction sandbox transactions:
1. In the RevenueCat Dashboard, navigate to **Project Settings** > **Apps** > **Test Store**.
2. Create test products corresponding to `ridermate_pro_monthly` and `ridermate_pro_yearly`.
3. Link both to the `default` offering and `rider_pro` entitlement.

---

## 3. Secure Runtime Configuration (Zero Secrets Committed)

The public Android RevenueCat SDK key is injected at compile time via Dart defines. **No private API keys or service account credentials should ever be committed to git.**

### Debug & Testing Command
```powershell
flutter pub get
flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=goog_REPLACE_WITH_PUBLIC_KEY
```

### Release APK Build Command
```powershell
flutter build apk --release --dart-define=REVENUECAT_ANDROID_API_KEY=goog_REPLACE_WITH_PUBLIC_KEY
```

### Fallback & Graceful Degradation
If `REVENUECAT_ANDROID_API_KEY` is not provided:
- The app initializes without crashing.
- `RevenueCatConfig.isConfigured` returns `false`.
- A warning is logged to debug console: `RevenueCat: missing Android public SDK key. Subscriptions disabled.`
- The paywall gracefully notifies the rider that subscriptions are currently unavailable.
- All core application features and safety systems continue operating uninterrupted.

---

## 4. Monetization Philosophy: Safety Is Never Paywalled

RiderMate strictly adheres to an ethical monetization boundary. **Essential safety features are hardcoded as 100% free and cannot be gated:**

| Feature | Access Tier | Gating Status |
| :--- | :--- | :--- |
| **SOS Emergency Countdown & Dispatch** | Free | **NEVER GATED** |
| **Emergency Contacts Management & SMS** | Free | **NEVER GATED** |
| **Crash Detection Alerts** | Free | **NEVER GATED** |
| **Real-Time GPS Ride Tracking** | Free | **NEVER GATED** |
| **Offline Vector Maps & Local Storage** | Free | **NEVER GATED** |
| **Basic Ride History & Local Stats** | Free | **NEVER GATED** |
| **AI Ride Coach & Telemetry Trends** | Pro (`rider_pro`) | Gated via `PremiumGate` |
| **Vehicle Intelligence Diagnostics** | Pro (`rider_pro`) | Gated via `PremiumGate` |
| **Long-Term Performance Trends** | Pro (`rider_pro`) | Gated via `PremiumGate` |
| **Cloud Sync & Squad Telemetry** | Pro (`rider_pro`) | Gated via `PremiumGate` |

---

## 5. Architectural Source of Truth

- **Single Authority:** Subscription and entitlement validity are strictly derived from RevenueCat's `CustomerInfo.entitlements.active['rider_pro']`.
- **No Local Spoofing:** No local `SharedPreferences` or SQLite booleans are used to bypass subscription checks.
- **Customer Isolation:** When a user logs in or switches accounts, `RevenueCatService.identify(userId)` is called. When logging out, `RevenueCatService.logout()` invalidates cached customer data to prevent entitlement leakage across profiles.

---

## 6. Testing & CI Verification

The test suite runs deterministically without physical devices or active platform channels using the `PurchasesAdapter` abstraction:

```powershell
# Run the complete RevenueCat test suite
flutter test test/revenuecat_test.dart
```

### Verification Coverage
1. Missing SDK key handling (safe no-op).
2. Successful service initialization.
3. Entitlement resolution (`false` when absent).
4. Entitlement resolution (`true` when active).
5. Dynamic monthly/annual package extraction.
6. End-to-end purchase flow and entitlement activation.
7. Restore purchases flow with positive confirmation.
8. User logout and customer state reset.
9. Multi-user identity isolation (User A vs User B).
10. Empty catalog / missing offerings handling.
11. Human-friendly error translation (`PurchasesErrorCode`).
12. `PremiumGate` widget rendering (locked teaser vs unlocked child).

---

## 7. Shipaton Submission Checklist

- [x] Work committed strictly to `feature/revenuecat`.
- [x] Zero hardcoded API keys or secret credentials.
- [x] Package ID verified: `com.ridermate.ridermate`.
- [x] Entitlement verified: `rider_pro`.
- [x] Offering verified: `default`.
- [x] Products configured: `ridermate_pro_monthly`, `ridermate_pro_yearly`.
- [x] Safety features 100% free and unguarded.
- [x] 12/12 unit and integration tests passing.
- [x] `flutter analyze` clean with 0 warnings.
- [ ] Connect RevenueCat Project ID to Devpost submission.
- [ ] Add student verification email for Next Gen category (if eligible).
- [ ] Record 2-minute demo video showcasing RiderMate Pro and safety-first gating.
- [ ] Keep repository public under open-source license.
