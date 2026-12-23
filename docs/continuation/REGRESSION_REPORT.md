# Regression Report — RiderMate 2.0

| ID | Area | Issue / Regression | Resolution | Verification |
| --- | --- | --- | --- | --- |
| R-01 | Navigation | 4-tab simplified shell & global redirects bypassed classic experience | `CLASSIC_NAV` & `EXTENDED_CATALOG` default `true`; `/weather` routes to `RiderHelp(weather: true)` (avoiding hardcoded Mumbai in `WeatherDetailsScreen`) | `navigation_group_test.dart`, `rider_nav_golden_test.dart` |
| R-02 | Maps | Permission branch replaced map; waiting overlay hid tiles until GPS fix | `RealMapView` always mounts `FlutterMap` with Esri light/dark tiles, separate location action, and recorded route `CameraFit` | `maps_navigation_test.dart`, `real_map_view.dart` |
| R-03 | Route planning | Provider failure produced synthetic 15.4 km / 24 min fallback | `OsrmRoutingService` fails closed returning `[]`; `RoutePlanningScreen` shows explicit unavailable state | `maps_navigation_test.dart` |
| R-04 | Group rides | Buried access & sample members/invites | Direct Home/planner access, accepted local friends only, honest local session labels | `navigation_group_test.dart` |
| R-05 | Emergency SOS | Safety dispatch & OS termination recovery | Snapshot contacts, channel deadlines (1100/1900/1100 ms), SQLite cold-start reconciliation without replay | `phase01_sos_test.dart`, `release_recovery_test.dart`, `sos_countdown_navigation_test.dart`, `sos_privacy_test.dart` |
| R-06 | UI/UX & Motion | Opaque `GlassCard`, flat buttons, missing splash/onboarding motion | Restored `GlassCard` backdrop blur, `PrimaryButton` gradients, `SplashScreen` motion, `OnboardingScreen` image slides | `refinement_test.dart`, `rider_nav_golden_test.dart` |
| R-07 | Cross-branch Pro/Invite | `04019749` `RiderProScreen` & `InviteLandingScreen` missing from `0c4b5138` | Restored preview screens & routes (`/pro`, `/join`, `/invite`); billing/referral writes remain unconfigured | `app_router.dart` |
| R-08 | Historical prototypes | Sample/simulated behavior on coach, awards, stats | Preview badges added on prototype paths | Source & route audit |
| R-09 | Squad codes | Unknown code feedback hidden under modal | Inline validation feedback for blank/unmatched squad codes | `squads_community_screen.dart` |
| RM-36 | Garage | Add vehicle dialog hid invalid year/odometer SnackBar behind modal | Field-specific scrollable alert above form; Edit preserves entered values | `rm36_test.dart` |
| RM-37 | Garage service row | Trailing `•` separator rendered when `workshopName` was blank | Conditionally omit separator when `workshopName.trim().isEmpty` in `garage_dashboard_screen.dart` | `rm36_test.dart` (new regression test) |
