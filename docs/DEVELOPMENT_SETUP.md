# RiderMate 2.0 — Development Setup & Contributing Guide

## 1. Prerequisites

- **Flutter SDK:** Version `3.41.7` (Dart `3.11.0`)
- **Android SDK:** API 21 minimum, API 34+ target (compiled against API 36)
- **Node.js:** v18+ for website development (`website/`)
- **Python:** 3.10+ for backend development (`backend/`)
- **Git:** 2.30+

---

## 2. Environment Configuration

### Flutter Environment
Dependencies are resolved through `pubspec.yaml`:
```bash
cd flutter
flutter pub get
```

### Compile-time Dart Defines
RevenueCat Android API key is injected at compile time:
```bash
--dart-define=REVENUECAT_ANDROID_API_KEY=goog_FgJenUyGwIZxYlfNOzgaTBfzcWn
```

---

## 3. Running & Testing

### Running Tests
Execute unit and integration suites:
```bash
# Run 23-scenario social test suite
flutter test test/social_system_test.dart

# Run RevenueCat subscription suite
flutter test test/revenuecat_test.dart

# Run full test suite
flutter test
```

### Static Analysis
Verify zero lint issues:
```bash
flutter analyze
```

### Running on Physical Device or Emulator
```bash
# Debug mode
flutter run --dart-define=REVENUECAT_ANDROID_API_KEY=goog_FgJenUyGwIZxYlfNOzgaTBfzcWn

# Release mode
flutter run --release --dart-define=REVENUECAT_ANDROID_API_KEY=goog_FgJenUyGwIZxYlfNOzgaTBfzcWn
```

---

## 4. Building Release APK

To produce a production-ready, signed release APK:
```bash
cd flutter
flutter build apk --release --dart-define=REVENUECAT_ANDROID_API_KEY=goog_FgJenUyGwIZxYlfNOzgaTBfzcWn
```
Output artifact location:
`flutter/build/app/outputs/flutter-apk/app-release.apk`

---

## 5. Website Development

The marketing and distribution portal is located in `website/`:
```bash
cd website
npm install
npm run dev     # Starts Vite dev server
npm run build   # Produces production distribution in dist/
```
