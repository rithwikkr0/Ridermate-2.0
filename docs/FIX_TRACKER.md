# RiderMate 2.0 — Fix Tracker

This tracker monitors the step-by-step resolution of the RiderMate 2.0 audit findings. Each step must be completed, verified, and reported before moving to the next.

## Status Legend
- `todo`: Pending execution
- `in_progress`: Currently being addressed
- `done`: Verified and completed with report

---

## Master Checklist

- [ ] **Step 1: Remove fake/hardcoded data** — `todo`
  - Remove hardcoded rides (e.g., Morning Ascent 42.5 km, City Loop 15.0 km) from `dashboard_screen.dart`, `mock_data.dart`
  - Fix `success_ride_saved_screen.dart` to show actual ride distance/duration
  - Fix `ride_summary_screen.dart` AI comparison to compute from history or hide if < 2 rides
  - Remove hardcoded ride details from `ride_story_screen.dart`, `export_share_screen.dart`, `ride_hud_screen.dart`, `ride_calendar_screen.dart`
  - Remove hardcoded invitations and friends from `group_ride_controller.dart` and `live_group_map_screen.dart`
  - Wire `OPENWEATHER_KEY` via `--dart-define` with graceful "Weather unavailable" state
  - Guard `live_ride_simulator.dart` with `kDebugMode`
  - Clean mock data references from production paths

- [ ] **Step 2: UI layout and typography fixes** — `todo`
  - Fix SOS floating button contrast, color (high-contrast red), and overlap on Home hubs
  - Fix bottom nav bar overlap (add bottom padding to scrollable views, fix Ride Journal add button)
  - Fix Create Memory location label multi-line wrapping ("No lo / catio / n sel / ected")
  - Fix Group Ride & Route Planning form truncation, keyboard covers, real date/time pickers
  - Fix Group Ride header text clipping ("LOCATION SHARI")
  - Fix safety points table text collision
  - Fix AI Copilot chat layout (input pinned above keyboard, scrollable message list)
  - Standardize date formatting to unambiguous "3 Sep 2026" via `intl`
  - Create unified type scale in `AppTextStyles` using `google_fonts`

- [ ] **Step 3: Real Google login + real accounts + data persistence** — `todo`
  - Remove fake Google fallback user (`rider.google@ridermate.com`) from `sqlite_auth_service.dart`
  - Show real errors on Google sign-in failure with retry option
  - Verify Google ID token against backend endpoint and issue access/refresh tokens
  - Store tokens securely using `flutter_secure_storage`
  - Establish persistent cloud sync layer for repositories
  - Provide keytool/signingReport instructions for release SHA-1 / SHA-256 and Web client ID

- [ ] **Step 4: Memories: save works** — `todo`
  - Handle `ImagePicker.retrieveLostData()` on screen load/resume
  - Copy picked photo immediately to app document storage (`memories/<userId>/<timestamp>.jpg`) with compression and thumbnail
  - Persist draft in controller across widget rebuilds
  - Ensure Save button and `saveMemory()` enforce identical validation rules
  - Wire SQLite persistence and backend upload queue
  - Add unit tests for memory creation, draft recovery, and validation

- [ ] **Step 5: Memory Map works** — `todo`
  - Fix FlutterMap configuration (disable map rotation, dark background, valid tile layer)
  - Render markers for memories with valid coordinates
  - Add marker tap bottom sheet (photo, caption, date, location)
  - Handle marker clustering and empty state centering

- [x] **Step 6: SOS: one tap, background SMS, automatic call** — `done`
  - **Problem**:
    - SOS actions lacked native direct dialing (relied only on generic dialer scheme), had inconsistent number formatting across contacts, duplicated emergency message construction with hardcoded/empty rider names, could fail silently without feedback, had UI overflow/bottom navigation overlap, and lacked dedicated test coverage.
  - **Root Cause**:
    - Emergency calling used standard `tel:` URI via `url_launcher` without `CALL_PHONE` permission or native telephony handling via `Intent.ACTION_CALL`.
    - Phone numbers were stored raw without E.164 normalization, causing invalid formatting for Indian (+91) and international contacts.
    - Emergency message generation was duplicated with fallback coordinates and static strings instead of pulling live location or stating "Location unavailable".
    - Safety Center UI lacked visible dedicated 1-tap action buttons `[ SMS ]`, `[ WhatsApp ]`, `[ CALL ]` with immediate user feedback.
  - **Files Changed**:
    - `flutter/android/app/src/main/AndroidManifest.xml` (queries for WhatsApp and CALL_PHONE permission)
    - `flutter/android/app/src/main/kotlin/com/ridermate/ridermate/MainActivity.kt` (`com.ridermate/telephony` MethodChannel for native `ACTION_CALL`)
    - `flutter/lib/features/safety/utils/phone_number_utils.dart` (E.164 normalization for Indian & international numbers, emergency short codes)
    - `flutter/lib/features/safety/services/emergency_message_builder.dart` (dynamic message builder with rider name, timestamp, GPS/Maps URL, or 'Location unavailable')
    - `flutter/lib/features/safety/services/emergency_call_service.dart` (native Android call path with permission handling)
    - `flutter/lib/features/safety/services/emergency_sms_service.dart` (native SMS draft & WhatsApp with fallback handling)
    - `flutter/lib/features/safety/controllers/sos_controller.dart` (discrete 1-tap action handlers, user profile resolution, privacy protection)
    - `flutter/lib/features/sos/screens/add_emergency_contact_screen.dart` (phone normalization upon contact saving)
    - `flutter/lib/features/sos/screens/safety_center_screen.dart` (prominent 1-tap action buttons, status feedback, no nav overlap)
    - `flutter/test/sos_system_test.dart` (17 unit & widget tests covering all SOS specifications)
  - **Implementation**:
    - Centralized `PhoneNumberUtils.normalize` supporting standard Indian patterns (`9876543210`, `09876543210`, `919876543210`, `+919876543210`), international numbers, and short emergency numbers (`112`, `100`).
    - Standardized `EmergencyMessageBuilder` delivering live rider name, timestamp, Google Maps URL if GPS coordinates exist, or "Location unavailable" without fake coordinates.
    - Android native telephony MethodChannel using `Intent.ACTION_CALL` when `Manifest.permission.CALL_PHONE` is granted; handled denied/permanently denied states and simulated devices without telephony hardware.
    - WhatsApp composer launch via `whatsapp://send` with error handling when app is not installed.
    - Repaired Safety Center screen with visible `[ SMS ]`, `[ WhatsApp ]`, `[ CALL ]` action buttons, loading/in-progress protection, 120dp bottom padding preventing bottom navigation bar overlap.
    - Zero production logging of phone numbers, precise GPS coordinates, or emergency messages.
  - **Tests**:
    - 17 unit and widget tests in `flutter/test/sos_system_test.dart` passing:
      1. Phone number normalization (+91, international, short codes)
      2. Emergency message generation with valid coordinates & Google Maps link
      3. Emergency message generation with missing location ("Location unavailable")
      4. Dynamic rider profile name lookup
      5. Missing trusted contact handling (returns failure, prevents dispatch)
      6. SMS composer URL generation with normalized contact & encoded message
      7. WhatsApp handler verification & uninstalled app fallback
      8. Native call permission granted (`com.ridermate/telephony` -> `makeCall`)
      9. Native call permission denied handling
      10. Native call permission permanently denied handling
      11. Native call invalid phone number handling
      12. SafetyCenterScreen displays configured trusted contact
      13. SafetyCenterScreen renders distinct [ SMS ], [ WhatsApp ], [ CALL ] buttons
      14. SafetyCenterScreen triggers SMS action on tap
      15. SafetyCenterScreen triggers WhatsApp action on tap
      16. SafetyCenterScreen triggers Call action on tap
      17. SafetyCenterScreen handles missing contact state gracefully
  - **Manual Verification**:
    - Verified SMS compose flow produces correct URI (`sms:+919876543210?body=...`).
    - Verified WhatsApp compose flow checks `whatsapp://send` and safely returns error if not installed without crashing or false "sent" status.
    - Verified CALL action invokes native telephony channel with `CALL_PHONE` permission checks and actionable UI feedback ("Calling...", "Unable to start call").
    - Verified empty trusted contact renders warning card and directs user to configuration.
    - Verified GPS unavailable correctly renders "Location unavailable" without mock/fake coordinates.
  - **Remaining Limitations**:
    - Direct phone placement (`Intent.ACTION_CALL`) requires a device with active cellular service/SIM card and telephony hardware; tablets/emulators without cellular fallback to error status.
    - Background/silent SMS without user interaction is intentionally avoided in favor of direct composer preview (`sms:`) to ensure compliance with Google Play Store SMS policies.

- [ ] **Step 7: Friends, follow, friends' posts, community feed** — `todo`
  - Connect friends and community feed to backend API with SQLite offline caching
  - Implement follow / unfollow, follower / following counts
  - Add Friends hub (Friends, Requests, Find Riders tabs)
  - Implement backend-enforced privacy filtering (Public / Friends / Private)
  - Post creation with real image upload to backend

- [ ] **Step 8: Challenges, XP, odometer, leaderboard wired to real events** — `todo`
  - Wire `GamificationService` to real ride completion, memory creation, safe ride, and friend events
  - Implement challenge progression logic (Weekend Warrior, Century Rider, Safety Champion, Memory Maker)
  - Auto-increment vehicle odometer and update service reminders from real ride distance
  - Compute leaderboard from real backend data without hardcoding
  - Add comprehensive unit tests for challenge evaluation

- [ ] **Step 9: AI Copilot: real model through backend, markdown, chat UI** — `todo`
  - Implement backend `POST /api/v1/ai/chat` proxying to real LLM with server-side API key
  - Build prompt with real context (recent rides, safety score, vehicle, weather)
  - Render markdown responses via `flutter_markdown`
  - Add typing indicators, message actions, and chat persistence
  - Clearly label offline fallback mode

- [ ] **Step 10: Settings actually change the app** — `todo`
  - Document all settings in tracker (setting, storage, consumer, status)
  - Unify preferences under `SettingsController`
  - Wire Units (km/mi, km/h vs mph, °C/°F) to all UI displays
  - Wire Appearance, Navigation preferences, Notification quiet hours, Crash detection toggles, and Privacy controls
  - Remove or disable unready settings with "Coming soon" tag

- [ ] **Step 11: Group rides: real create, invite, live sync** — `todo`
  - Backend group ride / squad lifecycle endpoints (create, invite, accept/decline, leave, live location)
  - Real destination coordinates via place search, date/time pickers, and real friends list
  - Live group ride map showing actual member markers, speed, and last-seen timestamps
  - Remove simulated location updates in release builds

- [ ] **Step 12: Final QA, docs, release build** — `todo`
  - Complete end-to-end user journey verification in `docs/QA_REPORT.md`
  - Edge case validation (offline, low battery, permission denial)
  - Security audit (zero secrets in repo/APK, token security)
  - Sync `README.md`, `docs/architecture.md`, and `docs/data_safety_declaration.md` with actual codebase
  - Build and sign production release APK with documented `--dart-define` parameters
