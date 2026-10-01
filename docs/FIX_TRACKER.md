# RiderMate 2.0 — Fix Tracker

This tracker monitors the step-by-step resolution of the RiderMate 2.0 audit findings. Each step must be completed, verified, and reported before moving to the next.

## Status Legend
- `todo`: Pending execution
- `in_progress`: Currently being addressed
- `done`: Verified and completed with report

---

## Master Checklist

- [x] **Step 1: Remove fake/hardcoded data** — `done`
  - **Problem**:
    - Dashboard screen showed hardcoded static rides ("Morning Ascent", "City Loop") and static weekly stats even when user had 0 rides.
    - `mock_data.dart` exposed hardcoded rides and static weekly stats consumed by parts of the UI.
    - `success_ride_saved_screen.dart` hardcoded 42.5 km and 1h 45m instead of showing the actual saved ride telemetry.
    - `ride_summary_screen.dart` showed hardcoded AI analysis stating 12% faster than last week instead of dynamically calculating historical comparisons.
    - `ride_story_screen.dart`, `export_share_screen.dart`, `ride_hud_screen.dart`, and `ride_calendar_screen.dart` displayed hardcoded sample data rather than live ride telemetry and calendar history.
    - `group_ride_controller.dart` used a static `'user_host'` placeholder for host ID.
    - `weather_service.dart` used a hardcoded fallback API key and returned fake mock weather data when requests failed.
    - `live_ride_simulator.dart` ran fake ride coordinate streams without build mode restrictions.
  - **Root Cause**:
    - Legacy placeholders were left in screens instead of binding to `RideController.rides`, `selectedRide`, and live telemetry.
    - Weather feature lacked graceful offline / missing API key state handling, resulting in hardcoded dummy weather values.
  - **Files Changed**:
    - `flutter/lib/core/constants/mock_data.dart` (emptied static `recentRides` and `weeklyStats`; replaced hardcoded notification ride text)
    - `flutter/lib/features/home/screens/dashboard_screen.dart` (dynamic recent rides list with empty state, dynamic weekly stats calculation, dynamic weather pill)
    - `flutter/lib/features/home/screens/weather_details_screen.dart` (graceful "Weather Unavailable" card with retry button)
    - `flutter/lib/features/rides/screens/success_ride_saved_screen.dart` (bound to actual distance and duration from `RideController.selectedRide`)
    - `flutter/lib/features/rides/screens/ride_summary_screen.dart` (dynamic historical speed comparison or baseline message when < 2 rides)
    - `flutter/lib/features/rides/screens/ride_story_screen.dart` (dynamic title, date, distance, and avg speed with empty state)
    - `flutter/lib/features/rides/screens/export_share_screen.dart` (dynamic title, distance, and duration of selected ride)
    - `flutter/lib/features/rides/screens/ride_hud_screen.dart` (real-time telemetry binding when tracking; standby 0.0 values when idle)
    - `flutter/lib/features/rides/screens/ride_calendar_screen.dart` (month navigation, dynamic ride markers by date, ride selection cards)
    - `flutter/lib/features/rides/services/live_ride_simulator.dart` (guarded with `kDebugMode`)
    - `flutter/lib/features/weather/services/weather_service.dart` (reads `OPENWEATHER_KEY` from environment via `--dart-define`, returns `NetworkError` on missing key/network failure)
    - `flutter/lib/features/weather/controllers/weather_controller.dart` (nullable `WeatherModel?`, exposes `isWeatherAvailable`, sets error state without fake data)
    - `flutter/lib/features/maps/controllers/group_ride_controller.dart` (dynamic normalized host ID)
    - `flutter/lib/features/community/screens/friends_home_screen.dart` (user session sync)
    - `flutter/lib/main.dart` (user session sync across controllers)
    - `flutter/test/weather_service_test.dart` (updated tests reflecting error state on missing API key)
  - **Tests**:
    - Unit tests: `test/weather_service_test.dart` (4/4 passed)
    - Ride engine regression tests: `test/ride_engine_test.dart` (40/40 passed)
    - Navigation group tests: `test/navigation_group_test.dart` (7/7 passed)
    - SOS regression tests: `test/sos_system_test.dart` (26/26 passed)
    - Static analysis: `dart analyze` (0 issues found across all modified files)
    - Build: `flutter build apk --debug` succeeded (`build\app\outputs\flutter-apk\app-debug.apk`)

- [x] **Step 2: UI layout and typography fixes** — `done`
  - **Problem**:
    - The SOS button on the home dashboard used `AppColors.error` (pastel coral/pink `0xFFFFB4AB`) which provided poor contrast (< 2.5:1) with white icons and sat too close to the bottom navigation bar.
    - Floating action buttons on screens hosted inside the bottom navigation shell (`journal_dashboard_screen.dart`, `social_feed_screen.dart`, `squads_community_screen.dart`) were positioned at standard bottom clearance, causing them to be occluded by the floating capsule `RmBottomNav`.
    - `create_memory_screen.dart` location card arranged location text and "Use Current Location" button in a tight horizontal row, leaving ~70px for the text and resulting in awkward character wrapping ("No lo / catio / n sel / ected").
    - `live_group_map_screen.dart` active ride header had an unbounded title row that pushed the right-side toggle off-screen, clipping "LOCATION SHARING" to "LOCATION SHARI".
    - `live_group_map_screen.dart` group ride creation modal lacked maximum height constraints, resulting in overflow when the virtual keyboard opened.
    - `traffic_points_screen.dart` points table used unbounded text rows where long rule descriptions collided with points penalty badges on smaller displays.
    - `ai_copilot_home_screen.dart` chat layout used an absolute `Stack` with hardcoded bottom offsets that was not attached to keyboard insets, causing the virtual keyboard to cover the input field.
    - Dates throughout the app were formatted using raw string concatenation `${dt.day}/${dt.month}/${dt.year}`, creating ambiguous international date interpretations (e.g. 3/9/2026).
  - **Root Cause**:
    - Inconsistent spacing and constraint management between floating navigation bars, modal sheets, and keyboard insets.
    - Lack of centralized date formatting utility leveraging `intl`.
    - Lack of dedicated high-contrast emergency color token.
  - **Files Changed**:
    - `flutter/lib/core/theme/app_colors.dart` (added `AppColors.sosRed = Color(0xFFDC2626)` with > 5:1 contrast ratio)
    - `flutter/lib/core/theme/app_text_styles.dart` (added `captionInter` alongside `caption` mono)
    - `flutter/lib/core/utils/date_formatters.dart` (centralized `formatDate`, `formatDateTime`, `formatDateShort`, `formatDateTimestamp` using `intl`)
    - `flutter/lib/features/home/screens/dashboard_screen.dart` (high-contrast red SOS button, 100dp bottom clearance above nav capsule, standardized date)
    - `flutter/lib/features/memories/screens/journal_dashboard_screen.dart` (elevated add photo FAB by 84dp above bottom nav bar)
    - `flutter/lib/features/community/screens/social_feed_screen.dart` (elevated post FAB by 84dp, increased feed bottom padding to 120dp, standardized date)
    - `flutter/lib/features/community/screens/squads_community_screen.dart` (elevated squad FAB by 84dp, increased scroll bottom padding to 130dp)
    - `flutter/lib/features/memories/screens/create_memory_screen.dart` (redesigned location card into vertical stack with full-width text and full-width GPS button, preventing text wrapping)
    - `flutter/lib/features/maps/screens/live_group_map_screen.dart` (wrapped title in `Expanded` with ellipsis, fixed switch row sizing, constrained modal sheet to 85% screen height, standardized date preview)
    - `flutter/lib/features/safety/screens/traffic_points_screen.dart` (wrapped rule labels in `Expanded` with spacing, preventing table text collisions)
    - `flutter/lib/features/ai/screens/ai_copilot_home_screen.dart` (redesigned to `SafeArea(child: Column)` with `Expanded` message list and pinned input bar directly above virtual keyboard)
    - `flutter/lib/features/community/screens/squad_details_screen.dart` (standardized date formatting via `DateFormatters.formatDateTime`)
    - `flutter/lib/features/rides/screens/ride_history_screen.dart` (standardized date formatting via `DateFormatters.formatDate`)
    - `flutter/lib/features/sos/screens/safety_history_screen.dart` (standardized date formatting via `DateFormatters.formatDateTime`)
    - `flutter/lib/features/rides/controllers/ride_controller.dart` (standardized date formatting via `DateFormatters.formatDateTime`)
    - `flutter/lib/features/garage/repositories/sqlite_garage_repository.dart` (standardized service due date via `DateFormatters.formatDate`)
  - **Tests**:
    - SOS regression tests: `test/sos_system_test.dart` (26/26 passed)
    - Ride engine tests: `test/ride_engine_test.dart` (40/40 passed)
    - Navigation group tests: `test/navigation_group_test.dart` (7/7 passed)
    - Weather service tests: `test/weather_service_test.dart` (4/4 passed)
    - Static analysis: `dart analyze` (0 issues found across all modified files)
    - Debug build: `flutter build apk --debug` verified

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
