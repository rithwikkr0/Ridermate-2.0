# RiderMate 2.0

RiderMate 2.0 is an Android app and optional low-cost Bluetooth device for existing motorcycles and scooters. It helps students, daily commuters, delivery riders, and solo riders tell someone they trust when they arrive or need help.

[Smart Living Round 1 idea brief](docs/smart-living-idea.md) · [Project website](https://green-coast-00868c100.7.azurestaticapps.net) · [Android download](https://green-coast-00868c100.7.azurestaticapps.net/download)

Android 2.0.1 (version code 51530206) adds persistent on-device check-ins and explicit SOS sharing actions. It also fixes ride recovery, plate handling, and onboarding on small screens. [Download the signed APK or read the release notes](https://github.com/rithwikkr0/Ridermate-2.0/releases/tag/v2.0.1).

The Android phone manages contacts, GPS, check-in timing and sharing. The ESP32-C3 bench prototype requests SOS from the paired phone over Bluetooth Low Energy. The core phone experience works without the accessory.

| Status | Features |
| --- | --- |
| Implemented, Android runtime unverified for Round 1 | Trusted contacts, manual SOS, map links, on-device arrival check-ins, ride tracking and history, maps and routes, group ride controls, ride insights, digital garage and service reminders. SOS opens an SMS draft or prefilled WhatsApp link for the rider to send. A call action opens the dialer. |
| Planned | Automatic contact escalation requires an authorized delivery provider. Road hazard information, nearby assistance, and document reminders are planned. The BLE accessory still needs physical validation. |
| Experimental | Motion-event detection. Compare simple motion rules with an on-device model and measure false prompts and missed test events before a supervised pilot. |

Prototype order is Android contacts, SOS, sharing and check-ins first, followed by the BLE bench test, then motion-event evaluation and a supervised pilot. **Hackathon lead** Rithwik K R.


## 🏗️ System Architecture

```mermaid
flowchart TD
    subgraph Presentation["Presentation Layer"]
        UI["Flutter UI (32+ Glassmorphic Screens)"]
        Widgets["Reusable Glass Cards & Controls"]
    end

    subgraph StateLayer["State Management"]
        Controllers["Provider Controllers (ChangeNotifier)"]
    end

    subgraph RepoLayer["Repository Abstraction"]
        Repos["Data Repositories"]
    end

    subgraph ServiceLayer["Service & Telemetry Layer"]
        WeatherService["OpenWeather API Service"]
        RideEngine["Haversine & Statistics Engine"]
        SafetyEngine["Crash Detection & SOS Countdown"]
        AiEngine["AiCoach & Prompt Builder"]
        GarageEngine["Fuel & Maintenance Engine"]
    end

    subgraph DataLayer["Data Sources"]
        LocalMock["Local SQLite v11 (Offline-First)"]
        RemoteBackend["FastAPI + Azure Cloud Backend"]
    end

    UI --> Controllers
    Controllers --> Repos
    Repos --> WeatherService
    Repos --> RideEngine
    Repos --> SafetyEngine
    Repos --> AiEngine
    Repos --> GarageEngine
    WeatherService & RideEngine & SafetyEngine & AiEngine & GarageEngine --> LocalMock
    WeatherService & RideEngine & SafetyEngine & AiEngine & GarageEngine --> RemoteBackend
```

---

## 🛠️ Technology Stack

- **Frontend**: Flutter (Dart) — Android-First target
- **Design System**: Custom Dark Glassmorphism with Circuit Orange (`#FF6B00`) tokens
- **State Management**: `provider` (MultiProvider pattern)
- **Routing**: `go_router`
- **Backend API**: FastAPI (Python 3.12/3.13) with JWT security & rate limiting
- **Database**: SQLite (v11 schema offline-first) / PostgreSQL (Azure / Cloud)
- **Cloud Storage**: Azure Blob Storage (`azure-storage-blob`) with signed SAS URLs
- **Telemetry & Maps**: Open-Meteo API, OpenStreetMap (OSM), OSRM routing

---

## 📁 Repository Folder Structure

```
Ridermate-2.0/
├── .gitignore
├── README.md
├── CHANGELOG.md
├── docs/
│   ├── ai_engine.md
│   ├── api_reference.md
│   ├── architecture.md
│   ├── authentication.md
│   ├── backend.md
│   ├── community_platform.md
│   ├── garage_management.md
│   ├── maps_navigation.md
│   ├── performance.md
│   ├── release_checklist.md
│   ├── release_notes.md
│   ├── ride_engine.md
│   ├── safety_engine.md
│   ├── security.md
│   └── testing.md
├── backend/
│   ├── Dockerfile
│   ├── main.py
│   ├── requirements.txt
│   ├── alembic/
│   ├── app/
│   │   ├── api/
│   │   ├── core/
│   │   ├── db/
│   │   ├── models/
│   │   └── schemas/
│   └── tests/
└── flutter/
    ├── pubspec.yaml
    ├── assets/
    ├── lib/
    │   ├── main.dart
    │   ├── core/
    │   ├── features/
    │   └── providers/
    └── test/
```

> 💡 **Design Reference**: UI design screens, specs, and HTML prototypes are archived in the [`design-reference` branch](../../tree/design-reference).

---

## ⚙️ Build & Local Installation

### Requirements
- **Flutter SDK**: `^3.11.5`
- **Java JDK**: OpenJDK 17 or JDK 21 (`JDK-21.0.12.8-hotspot`)
- **Android SDK**: API level 21+
- **ADB**: Android Debug Bridge

### Step-by-Step Setup

1. **Clone the Repository**:
   ```bash
   git clone https://github.com/rithwikkr0/Ridermate-2.0.git
   cd Ridermate-2.0/flutter
   ```

2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run Static Analyzer**:
   ```bash
   flutter analyze
   ```

4. **Run Unit & Integration Test Suite**:
   ```bash
   flutter test
   ```

5. **Build Production Release APK**:
   ```bash
   $env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-21.0.12.8-hotspot"
   flutter build apk --release
   ```

6. **Install onto Physical Device**:
   ```bash
   adb install -g -r build/app/outputs/flutter-apk/app-release.apk
   ```

---

## 📄 License
This project is licensed under the **MIT License** — see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Developer & Contact
- **Lead Architect & Developer**: RiderMate Development Team
- **GitHub**: [https://github.com/rithwikkr0/Ridermate-2.0](https://github.com/rithwikkr0/Ridermate-2.0)
