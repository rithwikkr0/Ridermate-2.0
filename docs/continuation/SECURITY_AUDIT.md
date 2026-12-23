# Security Audit — RiderMate 2.0

## Checks Performed
1. **Secrets & API Keys Scan**: Scanned `flutter/lib` and `backend/app` for `AIza...`, `sk-...`, hardcoded `api_key`, `SECRET_KEY`, and `password` assignments. **0 exposed secrets found.**
2. **Android Manifest Review** (`flutter/android/app/src/main/AndroidManifest.xml`):
   - `android:allowBackup="false"` — **PASS** (local SQLite/SOS data excluded from ADB/cloud backup).
   - `<receiver android:name=".SmsReceipt" android:exported="false" />` — **PASS** (not externally triggerable).
   - `<activity android:name=".MainActivity" android:exported="true">` — **PASS** (standard launcher activity).
   - Bluetooth permissions properly scoped with `neverForLocation` on `BLUETOOTH_SCAN` and `maxSdkVersion="30"` on legacy `BLUETOOTH`/`BLUETOOTH_ADMIN`.
3. **Authentication & SOS Guards**:
   - Google account chooser cancellation (`RM-002`) leaves signed-in account unchanged and creates no guest session.
   - Provider token validation (`RM-015`) fails closed on malformed/wrong-email/unsupported payloads.
   - SOS cold-start SQLite reconciliation marks in-flight interrupted attempts uncertain and never replays alerts.
4. **Input / Placeholder Audit**:
   - Eliminated remaining hardcoded `'Mumbai, MH'` location claim in `WeatherDetailsScreen`, fake calendar rides in `RideCalendarScreen`, and fake story stats in `RideStoryScreen`.
   - Zero real `TODO`/`FIXME`/`HACK`/`UnimplementedError` markers remaining in `flutter/lib`.

## Remaining Security / Privacy Items
- Multi-device group ride backend authorization & rate limiting require staging verification with two isolated test accounts.
- Production `google_auth_config.dart` OAuth client IDs and release signing keystore must remain excluded from public source commits.
- Lock-screen notification privacy and runtime permission recovery require physical verification on Android 16 (`V2437`).
