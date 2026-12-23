# Test Report — RiderMate 2.0 (2.0.1+51530218)

## Automated Static Analysis & Unit/Widget Tests

- **Flutter Analyze**: `flutter analyze --no-pub` — **0 issues found** (ran after final edit).
- **Flutter Test Suite**: `flutter test --no-pub -j 2 --reporter compact` — **329/329 tests passed** (includes new `Service history omits trailing separator when workshop is blank` test in `test/rm36_test.dart`).
- **Backend Pytest**: `pytest -q` in `backend/` — **23 passed**, 1 deprecation warning (`starlette.testclient` anyio `BlockingPortal`).

## Release APK Verification (`2.0.1+51530218`)

- **APK Path**: `C:\Users\rithw\.codex\rm-recovery\flutter\build\app\outputs\flutter-apk\app-release.apk`
- **Package / Version**: `com.ridermate.ridermate`, `versionName=2.0.1`, `versionCode=51530218`, `minSdk=24`, `targetSdk=36`
- **Size**: `69,316,239` bytes (~66.1 MB)
- **SHA-256**: `AAF90265E460E5E304E21DB49C37394BC2F1EDF01C0041D3B2740413FC8EC574`
- **Signing**: V2 Signer `CN=RiderMate, OU=Engineering, O=RiderMate, L=Bengaluru, ST=Karnataka, C=IN`, cert SHA-256 `b73a43d912fca47b7348dfcb6df06f304d405f61749a311d8d053cd6ef502bfc` (matches `51530217`).

## Device & Emulator Results

- **Physical Device `RSCESWNVKN8PGQ6P` (`vivo 1820`, Android 8.1.0, API 27, 720×1520)**:
  - In-place upgrade (`adb install -r`): **PASS** (`versionCode=51530218`, `versionName=2.0.1`).
  - Cold launch (`am start -W -n com.ridermate.ridermate/.MainActivity`): **PASS** (`Status: ok`, `TotalTime: 7419 ms`).
- **Target Physical Device `V2437` (Android 16, API 36, 1080×2408)**: **PENDING** (not connected via ADB in this session).
- **Emulator `emulator-5562` (Android 16, API 36)**: **BLOCKED / WEDGED** (`sys.boot_completed` empty, package service `DEAD_OBJECT` under low host RAM ~1.53 GB free).
