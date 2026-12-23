# Feature Audit — RiderMate 2.0

| Feature | Status | Evidence & Notes |
| --- | --- | --- |
| Emergency SOS | Implemented (test-mode & local dispatch) | `sos_controller.dart`, `sos_countdown_screen.dart`, `emergency_repository.dart`. Snapshot contacts, channel deadlines (1100/1900/1100 ms), SQLite interruption recovery. Live carrier delivery unverified. |
| Automatic crash detection | Partial / Experimental | `crash_detection_engine.dart`, `motion_baseline_test.dart`. Motion threshold unit-tested; physical impact/BLE board unverified. |
| Emergency contact management | Implemented | `emergency_contacts_screen.dart`, `add_emergency_contact_screen.dart`, SQLite persistence. |
| Emergency notifications | Partial | Local notification preferences & history persisted; lock-screen privacy & live push unverified. |
| Live location sharing | Partial | Coordinates included in SMS/WhatsApp draft payloads when GPS available; no live cloud streaming server verified. |
| Real-time GPS tracking | Implemented | `location_service.dart`, `ride_controller.dart`, `live_ride_tracking_screen.dart`, `active_ride_recovery_test.dart`. |
| Ride tracking & ride history | Implemented | SQLite persistence, pause/resume, cold-start draft recovery, `ride_history_screen.dart`, `ride_summary_screen.dart`. |
| Maps & navigation | Implemented | `real_map_view.dart` (Esri light/dark basemap), `route_planning_screen.dart`, `osrm_routing_service.dart`, `nominatim_place_search_service.dart`. |
| Accident-prone area alerts | Partial / Prototype | `heatmap_explorer_screen.dart` & `traffic_points_screen.dart` (local/preview data). |
| Ride check-ins | Implemented | `arrival_check_in.dart`, `arrival_check_in_screen.dart`, `arrival_and_ble_test.dart`. |
| Night ride monitoring | Partial | Preferences & safety settings present; automated night-ride escalation unverified. |
| Group rides | Partial (local session) | `live_group_map_screen.dart`, `group_ride_controller.dart`. Uses accepted local friends; no live multi-device WebSocket/backend sync verified. |
| Nearby emergency assistance | Planned | No live POI emergency service backend wired. |
| AI-powered riding insights | Partial / Preview | `ai_copilot_home_screen.dart`, `ai_engine_test.dart`, `RiderHelp`. Local insights & mock AI provider. |
| Vehicle management | Implemented | `garage_dashboard_screen.dart`, `sqlite_garage_repository.dart`, `rm36_test.dart`, `garage_system_test.dart`. |
| Service & maintenance reminders | Implemented | `garage_dashboard_screen.dart` service history & interval calculation; blank workshop separator fixed. |
| Authentication & account management | Implemented (local + FastAPI) | `sqlite_auth_service.dart`, `auth_controller.dart`, `release_recovery_test.dart`, `backend/tests/test_api.py`. |
| User profile | Implemented | `my_profile_screen.dart`, `edit_profile_screen.dart`. |
| Settings | Implemented | `settings_home_screen.dart`, `appearance_settings_screen.dart`, `safety_settings_screen.dart`, `navigation_settings_screen.dart`. |
| Offline functionality | Implemented | Offline-first SQLite v14, `offline_sync_engine.dart`, local ride/SOS/garage persistence. |
| IoT device integration architecture | Partial / Prototype | `handlebar_button.dart`, `handlebar_button_screen.dart`, `flutter_blue_plus`. Requires physical ESP32-C3 hardware for bench validation. |
