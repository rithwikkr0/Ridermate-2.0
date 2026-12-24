# Google Play Store Declarations Package — RiderMate 2.0 (`com.ridermate.ridermate`)

> Copy-paste-ready draft text for Google Play Console declarations. Review against your final production build, privacy policy URL, and Play Console prompts before submitting.

## 1. Permissions Declaration Form

### `SEND_SMS` / `CALL_PHONE` (Restricted)
- **Core Purpose**: Rider-initiated emergency SOS escalation when a rider triggers an SOS countdown (or confirms a motion event) and has explicitly enabled SMS/calling escalation and configured trusted contacts.
- **User-Facing Notice & Safety Guard**: Test Mode is ON by default. Users explicitly select trusted contacts, configure countdown duration, and can cancel during countdown. SOS clearly distinguishes attempted submission from carrier-confirmed delivery.
- **Compliant Alternative Plan**: If Google Play rejects direct `SEND_SMS` / `CALL_PHONE`, switch default dispatch to `sms:` (`ACTION_SENDTO`) and `tel:` (`ACTION_DIAL`) intents so no restricted SMS/call permissions are required.

### `ACCESS_BACKGROUND_LOCATION` (Restricted)
- **Core Purpose**: Continuous ride telemetry tracking and safety check-in monitoring while the rider's screen is locked or the app is backgrounded during an active ride.
- **Prominent Disclosure Required Before Request**:
  > *"RiderMate collects location data to track your active ride route, distance, speed, and emergency SOS coordinates even when the app is closed or not in use. Location is only collected while a ride or safety session is active."*
- **Review Video Checklist**: Show fresh install → prominent disclosure dialog → user taps Agree → system permission dialog → active ride started → screen locked / app backgrounded → foreground notification visible → ride stopped.

### `FOREGROUND_SERVICE_LOCATION`
- **Declared Service Type**: `location`
- **Justification**: Keeps active ride GPS recording and foreground status notification alive while the rider's phone is locked in a pocket or mount.

### `BLUETOOTH_SCAN` (`neverForLocation`) & `BLUETOOTH_CONNECT`
- **Justification**: Used exclusively to discover, bond, and receive emergency button events from the optional RiderMate ESP32-C3 handlebar button accessory. Never used to infer user location.

### `POST_NOTIFICATIONS`
- **Justification**: Active ride status, arrival check-in reminders, and safety alert notifications (requested at runtime on Android 13+).

## 2. Data Safety Form Draft

| Data Type | Collected | Shared | Ephemeral | Encrypted in Transit | Purpose |
| --- | --- | --- | --- | --- | --- |
| Account info (name, email, username) | Yes (local / optional cloud) | No | No | Yes (HTTPS) | App functionality, Account management |
| Precise / approximate location | Yes (during active ride/SOS) | Only to user-selected SOS contacts when rider enables live dispatch | No (local ride history) | Yes (HTTPS) | Ride tracking, maps, emergency SOS |
| Photos / audio (optional) | Yes (user-created memories) | No | No | Yes (HTTPS) | Ride journal memories |
| Contacts (optional) | Yes (user-selected emergency contacts) | No | No | Yes (HTTPS) | Emergency SOS contact selection |
| Crash logs / diagnostics | No third-party analytics SDK | No | — | — | Local error handling only |

## 3. Account Deletion Requirement
- **In-App Support**:
  - Local accounts: `Privacy & Security → Account Deletion & Sign Out → Delete Local Data` (`SqliteAuthService.deleteLocalAccount(userId)`).
  - Cloud backend: `DELETE /api/v1/auth/me` (clears `referred_by`, deletes `UserModel` with cascading relations; verified by `test_delete_account_endpoint`).
- **Required Before Play Launch**: Publish a public web page (e.g., `https://<your-domain>/delete-account`) linked in Play Console Data Safety allowing users to request account/data deletion outside the app.

## 4. App Content & Policy Notes
- **No Financial / Competition Revenue Module**: Confirmed absent from compiled source and live UI.
- **No Guaranteed Delivery Claim**: Play Store listing and in-app copy must explicitly state emergency SMS/call/WhatsApp delivery depends on OS permissions, network, and carrier availability.
