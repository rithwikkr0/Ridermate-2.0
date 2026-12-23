# Recovery Plan — RiderMate 2.0

## Execution Phases

1. **Recover Codex context & preserve source state** — Done. Inventoried all 4 worktrees and `RiderMate-Recovery` backups; saved `rm-recovery-dirty.patch` and created `antigravity/ridermate-recovery` in `C:\Users\rithw\.codex\rm-recovery`.
2. **Compare historical and current implementations** — Done. Verified `0c4b5138` vs `04019749` vs `51530215` vs `51530217` (`docs/recovery/HISTORICAL_VERSION_COMPARISON.md`).
3. **Establish feature & regression inventory** — Done. Audited all 22 required feature areas (`FEATURE_AUDIT.md`, `REGRESSION_REPORT.md`).
4. **Restore critical safety functionality** — Verified SOS countdown, cancellation, offline SQLite state reconciliation, test-mode dispatch guards, and Google chooser cancellation / provider validation tests.
5. **Restore maps, navigation & group rides** — Verified `RealMapView` always-mounted Esri basemap, `OsrmRoutingService` fail-closed behavior, `RoutePlanningScreen` outage messaging, and `LiveGroupMapScreen` local friend session.
6. **Restore remaining application features & polish** — Fixed blank workshop trailing separator in `garage_dashboard_screen.dart` and added widget regression test in `test/rm36_test.dart`.
7. **Execute automated & device verification** — Run `flutter analyze`, full `flutter test --no-pub -j 2`, backend `pytest`, and physical/emulator smoke verification on `RSCESWNVKN8PGQ6P` (`vivo 1820`).
8. **Generate & verify release APK** — Bump build to `2.0.1+51530218`, build signed release APK, verify `apksigner` / `aapt` / SHA-256 / install & cold launch, and update `SESSION_STATE.md`.
