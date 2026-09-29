# RiderMate 2.0 — Architecture & Engineering Specification

## 1. System Overview

RiderMate 2.0 is built on an **offline-first, zero-network-dependency architecture**. Every core subsystem operates fully without internet connectivity using a local SQLite embedded engine, synchronizing with optional cloud and backend services when network is available.

```
+-----------------------------------------------------------------------+
|                         Flutter Presentation Layer                    |
|       (Kinetic Precision Theme · Material 3 · Glassmorphism)         |
+-----------------------------------------------------------------------+
        |                                       |
        v                                       v
+------------------------------------+  +-------------------------------+
|      GoRouter Navigation Scope     |  |   Provider State Management   |
|   (Shell Routes · Deep Links)      |  |  (Auth · Rides · Community)   |
+------------------------------------+  +-------------------------------+
        |                                       |
        v                                       v
+-----------------------------------------------------------------------+
|                       Service & Domain Logic Layer                    |
|   (Ride Engine · Safety / SOS · Invitation · RevenueCat Service)     |
+-----------------------------------------------------------------------+
        |                                       |
        v                                       v
+------------------------------------+  +-------------------------------+
|     Local SQLite Engine (v13)      |  |   External Cloud / Backend    |
|   (Users · Friendships · Rides)    |  |  (FastAPI REST · RevenueCat)  |
+------------------------------------+  +-------------------------------+
```

---

## 2. Directory Structure

```
flutter/lib/
├── core/
│   ├── config/             # Compile-time defines & configuration
│   ├── errors/             # AppError & Result<T> monads
│   ├── notifications/      # Local notification service & scheduler
│   ├── router/             # GoRouter configuration & deep link handlers
│   ├── services/           # DatabaseService singleton (SQLite v13)
│   ├── theme/              # AppColors, AppTextStyles, Spacing
│   ├── vehicle_intelligence/# RTO lookup & Indian number plate heuristics
│   └── widgets/            # GlassCard, PrimaryButton, Cockpit HUD
├── features/
│   ├── achievements/       # XP, Badges, Milestone tracking
│   ├── ai/                 # AI Copilot, Pre/Post ride briefings
│   ├── analytics/          # Performance statistics & personal records
│   ├── auth/               # Registration, Login, Local password hashing
│   ├── community/          # Social feed, Friend graph, Invitations
│   │   ├── controllers/    # CommunityController
│   │   ├── models/         # FriendModel, PostModel, CommentModel
│   │   ├── repositories/   # SqliteFriendRepository, SqlitePostRepository
│   │   ├── screens/        # FriendsHomeScreen, Profile, InviteLanding
│   │   └── services/       # InvitationService
│   ├── garage/             # Vehicles, Maintenance records, Service alerts
│   ├── home/               # Dashboard, Weather, HUD quick launch
│   ├── maps/               # Live navigation, Mapbox / OSM tiles, Route planning
│   ├── memories/           # Ride journal, Media collection, Map pins
│   ├── onboarding/         # First-time user onboarding & permissions
│   ├── profile/            # User profile, Emergency contacts
│   ├── rides/              # Live telemetry engine, Sensor fuses, Cold recovery
│   ├── sos/                # Safety Center, Crash alerts, 10s countdown
│   └── subscription/       # RevenueCat integration, Rider Pro paywall
```

---

## 3. Database Schema (Version 13)

The local SQLite database (`ridermate.db`) contains 18 normalized tables:

1. `users` — User profiles, credentials, preferences, achievements.
2. `rides` — Completed ride headers and summary metrics.
3. `ride_points` — High-frequency GPS coordinates, speed, elevation.
4. `active_ride_draft` — Cold-start crash recovery for active rides.
5. `active_ride_points` — High-frequency recovery points for active ride.
6. `vehicles` — Garage vehicles, engine CC, license plates, service intervals.
7. `maintenance_records` — Service logs, replacement parts, costs.
8. `emergency_contacts` — Critical safety contacts and relationship tags.
9. `sos_events` — Emergency activations, timestamps, dispatch logs.
10. `traffic_violations` — Automatic speed limit warnings and violations.
11. `friendships` — Directional graph supporting Following and Mutual connections.
12. `friend_requests` — Pending incoming and outgoing friend requests.
13. `blocked_users` — Bidirectional moderation blocks.
14. `user_invitations` — Referral invite codes, redemption records.
15. `social_posts` — Feed posts with privacy controls.
16. `post_likes` — Idempotent likes.
17. `comments` — Threaded and flat comments.
18. `saved_posts` — User bookmark collections.

---

## 4. Key Engineering Guarantees

1. **Safety Exemption:** Life-saving SOS, crash alerts, and emergency contact features are exempted from paywalls.
2. **Deterministic State Machine:** Relationships follow strict transitions between 7 states without race conditions.
3. **Idempotence:** Likes, friend requests, and invite redemptions can be retried safely without duplicate rows.
4. **Multi-User Isolation:** Cache invalidation ensures complete data privacy across account switches on shared devices.
