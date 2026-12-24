# Release Readiness — RiderMate 2.0

**Verdict: Release Candidate (NOT yet approved for general Google Play production release).**

## Google Play & Policy Checklist
| Gate | Status | Notes |
| --- | --- | --- |
| Package ID & SDKs | PASS | `com.ridermate.ridermate`, `minSdk=24`, `targetSdk=36` |
| Signing (V2) | PASS | Consistent V2 cert SHA-256 `b73a43d912fca47b7348dfcb6df06f304d405f61749a311d8d053cd6ef502bfc` across `51530217`–`51530220` |
| `allowBackup="false"` & `exported` | PASS | `SmsReceipt` receiver `exported="false"`; only `MainActivity` exported as launcher |
| `SEND_SMS` / `CALL_PHONE` / `ACCESS_BACKGROUND_LOCATION` | POLICY REVIEW REQUIRED | Google Play requires sensitive-permission declaration forms and justification video before public release |
| Account Deletion Flow | PARTIAL | Fixed fake `"Delete Permanently"` button in `PrivacySecurityScreen` to truthfully explain local-only mode and actually call `AuthController.logout()`. Full cloud deletion endpoint/flow required before public Play launch. |
| Privacy Policy & Terms Routes | PRESENT | `/privacy-policy` and `/terms` wired in `app_router.dart` |
| Competition Revenue Module | REMOVED | Confirmed 0 matches in compiled source (`flutter/lib`, `flutter/test`, `backend/app`, `backend/tests`, `pubspec.yaml`) |

## Blocking External Dependencies / Hardware Gates
1. **Android 16 (`V2437`) Physical Verification**: Not connected via ADB during continuation sessions (`emulator-5562` also wedged with `DEAD_OBJECT`). Re-run full API 36 matrix before release.
2. **Emergency Carrier Delivery**: Live SMS/WhatsApp/call dispatch and dual-SIM behavior require controlled real-SIM validation.
3. **Multi-Device Group Ride Sync**: Backend WebSocket/sync server & two-account authorization testing not yet deployed/verified.
4. **Physical ESP32-C3 BLE Accessory**: UUIDs (`90f1a000/1/2...`) and 9-byte event protocol verified in code/tests only; bench hardware test pending.
5. **Cloud Account Deletion**: Required by Google Play Data Safety policy if cloud accounts are enabled in production.
