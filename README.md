# RiderMate 2.0 — Production Mobility Platform

![RiderMate Logo](flutter/assets/images/ridermate_icon.png)

[![Flutter](https://img.shields.io/badge/Flutter-3.41.7-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.11.0-0175C2?logo=dart)](https://dart.dev)
[![Version](https://img.shields.io/badge/Version-v2.2.0--complete--qa-FF6B00)](#versioning)
[![Website](https://img.shields.io/badge/Website-Azure%20Static%20Web%20Apps-0078D4?logo=microsoftazure)](https://green-coast-00868c100.7.azurestaticapps.net)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](#license)
[![Build Status](https://img.shields.io/badge/Build-Passing-brightgreen)](#verification)
[![Test Suite](https://img.shields.io/badge/Social%20Tests-23%2F23%20Passed-success)](#testing)
[![RevenueCat](https://img.shields.io/badge/RevenueCat-Production%20Hardened-FF6B00)](#subscriptions)

---

## 🌐 Official Marketing & Download Website
- **Live Portal:** [https://green-coast-00868c100.7.azurestaticapps.net](https://green-coast-00868c100.7.azurestaticapps.net)
- **Direct Release APK Download:** [https://green-coast-00868c100.7.azurestaticapps.net/downloads/RiderMate-2.0.apk](https://green-coast-00868c100.7.azurestaticapps.net/downloads/RiderMate-2.0.apk)
- **APK Checksum (SHA-256):** `9A260ADA2EF3A4C0439D10BDAE1319DE649F29AAC2E0748E231669A5D5FE9732` (73.2 MB)
- **Referral Squad Hub / Deep Links:** `/join?ref=...` and `/invite?ref=...`
- **Data Safety Declaration:** [https://green-coast-00868c100.7.azurestaticapps.net/data-safety](https://green-coast-00868c100.7.azurestaticapps.net/data-safety)
- **Privacy Policy:** [https://green-coast-00868c100.7.azurestaticapps.net/privacy](https://green-coast-00868c100.7.azurestaticapps.net/privacy)

---

## 📌 Project Overview
**RiderMate 2.0** is an Android-first, production-grade smart mobility application designed for motorcyclists and cycling enthusiasts. It provides high-precision GPS ride telemetry, an offline-first SQLite database architecture, AI voice coaching, an automated crash detection & SOS safety system, digital garage maintenance logs, live OpenWeather telemetry, and a complete 7-state social and friendship graph.

Built with a dark glassmorphic design system using **Circuit Orange (`#FF6B00`)** tokens, RiderMate 2.0 operates with zero network dependency while seamlessly synchronizing with optional cloud services when online.

---

## 🔥 Key Feature Modules

| Feature Module | Description | State |
| :--- | :--- | :--- |
| **🤝 7-State Social & Friends** | Full relationship state machine: `NONE`, `FOLLOWING`, `FOLLOWED_BY`, `MUTUAL`, `REQUEST_SENT`, `REQUEST_RECEIVED`, `BLOCKED`. Case-insensitive discovery across username, full name, and phone. | **Audited & 100% Tested** |
| **🔗 Modern Friend Invitations** | Native share sheet generation with deep linking (`/join?ref=...` and `/invite?ref=...`), custom invite codes (`RM-XXXXXX`), and auto-connecting friends upon registration. | **Audited & 100% Tested** |
| **🛡️ SOS Safety Center** | **100% Free Tier Guaranteed.** Crash alert countdown, emergency contact dispatch via SMS/WhatsApp, and telemetry snapshots are permanently free and never paywalled. | **Permanently Free** |
| **💎 Rider Pro (RevenueCat)** | Production-hardened in-app purchases with compile-time Dart define `--dart-define=REVENUECAT_ANDROID_API_KEY=...`. Multi-tier dynamic packages and clean offline failover. | **Audited & Verified** |
| **🏎️ Ride Telemetry Engine** | Haversine distance telemetry, speed monitoring, elevation tracking, calories burned, cold-start recovery, and GPX/PDF export. | **Connected & Verified** |
| **🏍️ 50+ Motorcycle Garage** | Comprehensive motorcycle catalogue across 11 brands, flexible Indian RTO plate recognition (including BH and short series), fuel economy logs, and service reminders. | **Live & Connected** |
| **🤖 AI Copilot** | Natural language riding assistant, pre-ride readiness scoring, post-ride defensive analysis, and offline rule-based fallback. | **Connected** |
| **☀️ Live Weather Engine** | Real-time OpenWeather integration, wind & humidity metrics, hourly forecasts, and automated Ride Suitability Score (0-100%). | **Live Telemetry** |
| **🗺️ Maps & Navigation** | Dynamic Dark Matter maps, OpenStreetMap integration, route options (Fastest/Scenic/Mountain), saved routes, and heatmap explorer. | **Connected** |
| **📸 Moments & Ride Journal** | Photo collections, voice note recordings, map pin overlays, and memory replay. | **Connected** |

---

## 🏗️ System Architecture

```mermaid
flowchart TD
    subgraph Presentation["Presentation Layer (Flutter 3.41.7)"]
        UI["Flutter UI (36+ Dark Glassmorphic Screens)"]
        Nav["GoRouter Shell Navigation & Deep Links (/join, /invite)"]
    end

    subgraph StateLayer["State Management (Provider)"]
        Controllers["Controllers (Auth, Rides, Community, Subscription)"]
    end

    subgraph DomainLayer["Domain & Business Logic Layer"]
        RideEngine["Haversine & Statistics Engine"]
        SafetyEngine["Crash Detection & SOS Countdown (100% Free)"]
        InviteService["InvitationService & Deep Link Resolver"]
        SubService["RevenueCat Subscription Service"]
    end

    subgraph DataLayer["Persistence Layer"]
        LocalDb["Local SQLite v13 Engine (18 Tables)"]
        RemoteBackend["FastAPI Backend REST Endpoints"]
    end

    UI --> Nav
    Nav --> Controllers
    Controllers --> DomainLayer
    DomainLayer --> LocalDb
    DomainLayer --> RemoteBackend
```

---

## ⚙️ Build & Local Installation

### Prerequisites
- **Flutter SDK:** Version `3.41.7` (Dart `3.11.0`)
- **Java JDK:** OpenJDK 17 or JDK 21 (`JDK-21.0.12.8-hotspot`)
- **Android SDK:** API 21 minimum, API 34+ target (compiled against API 36)
- **Node.js:** v18+ for marketing website (`website/`)

### Setup & Compilation
1. **Clone the Repository:**
   ```bash
   git clone https://github.com/rithwikkr0/Ridermate-2.0.git
   cd Ridermate-2.0/flutter
   ```

2. **Install Dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run Static Analysis:**
   ```bash
   flutter analyze
   ```

4. **Execute Automated Test Suites:**
   ```bash
   # Dedicated 23-scenario social test suite
   flutter test test/social_system_test.dart

   # RevenueCat subscription verification suite
   flutter test test/revenuecat_test.dart

   # Friend regression suite
   flutter test test/friend_system_test.dart

   # Vehicle intelligence suite
   flutter test test/vehicle_intelligence_test.dart
   ```

5. **Build Production Release APK:**
   ```bash
   flutter build apk --release --dart-define=REVENUECAT_ANDROID_API_KEY=goog_FgJenUyGwIZxYlfNOzgaTBfzcWn
   ```

6. **Install onto Physical Device:**
   ```bash
   adb install -g -r build/app/outputs/flutter-apk/app-release.apk
   ```

---

## 📑 Detailed Documentation
- [Comprehensive Product QA Report](docs/COMPLETE_QA_REPORT.md)
- [Social & Friendship Feature Audit Report](docs/SOCIAL_FEATURE_TEST_REPORT.md)
- [Architecture & Database Specification](docs/ARCHITECTURE.md)
- [Development Setup Guide](docs/DEVELOPMENT_SETUP.md)
- [Security & Privacy Architecture](docs/SECURITY.md)
- [Release Notes v2.2.0](docs/RELEASE_NOTES.md)
- [Final Release Certification Report](docs/FINAL_RELEASE_REPORT.md)

---

## 📄 License
This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Developer & Maintainer
- **Lead Developer**: RiderMate Development Team
- **GitHub**: [https://github.com/rithwikkr0/Ridermate-2.0](https://github.com/rithwikkr0/Ridermate-2.0)
