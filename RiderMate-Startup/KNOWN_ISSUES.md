# Open checks by priority

Use only mock dispatch. Do not install the archived binary for a pilot. Review [release notes](06_App_Audit/RiderMate_Release_Notes.md).

## P0

- **Emergency contacts**. Legacy records require migration. Verify account separation and primary fallback. See `flutter/test/emergency_contact_migration_test.dart`.
- **SOS button**. Active event created after location lookup. Check rapid retrigger and cold start. See `flutter/lib/features/safety/controllers/sos_controller.dart`.
- **Emergency calling**. Opens the dialer. Check missing handler without placing calls. See `flutter/lib/features/safety/services/emergency_call_service.dart`.
- **SMS**. Opens a draft only. Check encoding and absent SMS handler. See `flutter/lib/features/safety/services/emergency_sms_service.dart`.
- **WhatsApp**. External handoff cannot prove receipt. Test app absent and user cancellation. See `flutter/lib/features/safety/services/emergency_sms_service.dart`.
- **Location sharing**. Message contains a static pin or unavailable label. Verify cached fix age. See `flutter/lib/features/safety/services/emergency_sms_service.dart`.
- **Accident detection**. Motion events cannot confirm a collision. Measure false alerts on a controlled rig. See `flutter/lib/features/safety/services/crash_detection_engine.dart`.
- **Countdown and cancellation**. Session guards exist. Cancel during delayed GPS and ensure no new event. See `flutter/lib/features/safety/controllers/sos_controller.dart`.
- **SQLite migrations**. Schema upgrades exist. Test populated legacy databases and rollback on error. See `flutter/lib/core/services/database_service.dart`.
- **Cloud sync**. Implicit SOS uploads disabled locally. Require authenticated access and deletion controls. See `flutter/lib/features/safety/services/emergency_sync_service.dart`.
- **Privacy**. Older binaries may send sensitive event data. Replace before a real-world pilot. See `flutter/lib/features/safety/services/emergency_sync_service.dart`.

## P1

- **Authentication and onboarding**. Session routing and onboarding exist. Test expired tokens and failed OTP. See `flutter/lib/features/auth/controllers/auth_controller.dart`.
- **Ride check-ins**. Missed check-in exposes a manual draft. Test app suspension across deadline. See `flutter/lib/features/safety/controllers/arrival_check_in.dart`.
- **Ride tracking**. GPS stream feeds ride state. Compare restart recovery against a recorded track. See `flutter/lib/features/rides/controllers/ride_controller.dart`.
- **GPS accuracy**. Accuracy and signal labels exist. Inject stale and noisy fixes at boundaries. See `flutter/lib/features/rides/controllers/ride_controller.dart`.
- **Live navigation**. Route UI and OSRM client exist. Validate rerouting and lost connectivity. See `flutter/lib/features/maps/screens/live_navigation_screen.dart`.
- **Group riding**. Group state needs a two-device consistency and stale marker test. See `flutter/lib/features/maps/controllers/group_ride_controller.dart`.
- **AI features**. Coach client exists. Validate offline fallback and review advice before use. See `flutter/lib/features/ai/services/azure_safety_coach_service.dart`.
- **Background execution**. Foreground location permissions declared. Test screen lock and OS process death. See `flutter/android/app/src/main/AndroidManifest.xml`.
- **Offline functionality**. Queue present. Replay conflicting updates after reconnection and check duplicates. See `flutter/lib/core/sync/offline_sync_engine.dart`.
- **Azure integration**. REST client and isolated API tests exist. Verify staging separately with approval. See `flutter/lib/core/network/azure_api_client.dart`.
- **Bluetooth**. Nine-byte events distinguish test and SOS. Test disconnect and repeated IDs on hardware. See `flutter/lib/features/safety/controllers/handlebar_button.dart`.
- **Android permissions**. BLE, location, media, contacts and audio declared. Review minimum access and denial paths. See `flutter/android/app/src/main/AndroidManifest.xml`.
- **Error handling**. Periodic location exceptions are swallowed. Expose stale state without logging coordinates. See `flutter/lib/features/safety/controllers/sos_controller.dart`.

## P2

- **User profile**. Editing flow exists. Reopen after an offline edit and compare cloud state. See `flutter/lib/features/profile/screens/edit_profile_screen.dart`.
- **Dashboard**. Home aggregates several modules. Check empty accounts and text scaling. See `flutter/lib/features/home/screens/dashboard_screen.dart`.
- **Accident-prone alerts**. Map visualization does not establish a hazard feed. Validate source and alert radius. See `flutter/lib/features/maps/screens/heatmap_explorer_screen.dart`.
- **Night monitoring**. No dedicated monitor verified. Define opt-in, triggers and stop controls. See `flutter/lib/features/safety/services/safety_score_calculator.dart`.
- **Vehicles**. Local garage repository exists. Verify ownership and duplicate registrations. See `flutter/lib/features/garage/repositories/sqlite_garage_repository.dart`.
- **Service reminders**. Reminder rules alone do not prove delivery. Test overdue notices after restart. See `flutter/lib/features/garage/services/garage_reminder_engine.dart`.
- **Nearby assistance**. Friend discovery does not establish responder availability. Define consent and coverage. See `flutter/lib/features/community/screens/friends_home_screen.dart`.
- **Notifications**. In-app inbox exists. Test permission refusal and delayed delivery. See `flutter/lib/features/home/screens/notification_center_screen.dart`.
- **Battery and performance**. 15-second active location refresh may overlap slow calls. Profile wake time and serialize. See `flutter/lib/features/safety/controllers/sos_controller.dart`.
- **Responsiveness and accessibility**. No device evidence. Check TalkBack, 200% text, rotation and compact widths. See `flutter/lib/features/home/screens/dashboard_screen.dart`.
