# RiderMate 2.0 Release Notes

## Version 2.2.0 (Complete Product QA & Social System)
**Release Date:** September 29, 2026  
**Build Number:** `20260929`  
**Git Tag:** `v2.2.0-complete-qa`  
**Target Platform:** Android (API 26+)  
**APK Size:** 73.2 MB  
**SHA-256 Checksum:** `9A260ADA2EF3A4C0439D10BDAE1319DE649F29AAC2E0748E231669A5D5FE9732`  

---

### Highlights & New Features

#### 🤝 Complete Social & Friendship System
- **7 Relationship States:** Full support for `NONE`, `FOLLOWING`, `FOLLOWED_BY`, `MUTUAL`, `REQUEST_SENT`, `REQUEST_RECEIVED`, and `BLOCKED`.
- **Follow & Unfollow:** Follow other riders directly or build mutual friend networks with full offline SQLite storage.
- **Rider Discovery:** Case-insensitive search supporting searches by username, full name, or phone number.
- **User Moderation:** Block and unblock riders with automatic bidirectional exclusion from feeds, search, and interactions.

#### 🔗 Modern Friend Invitation & Referral System
- **Custom Invite Codes:** Standardized format `RM-XXXXXX` generated per user.
- **Deep Linking Support:** Direct URL routing for `/join?ref=...` and `/invite?ref=...`.
- **Inviter Preview:** Landing page displaying inviter's avatar, rider level, total distance, and bio.
- **Auto-Connect upon Registration:** Registering with a referral code automatically connects both riders as mutual friends and dispatches reciprocal in-app notifications.

#### 🛡️ Life-Critical SOS Safety Center
- **100% Free Guarantee:** Rider safety features (crash countdown, emergency contact dispatch, GPS snapshots) are permanently free and never restricted by subscription gates.

#### 💎 Rider Pro Subscriptions (RevenueCat Production Hardening)
- Verified with compile-time Dart define: `--dart-define=REVENUECAT_ANDROID_API_KEY=goog_FgJenUyGwIZxYlfNOzgaTBfzcWn`.
- Dynamic package rendering for monthly and annual tiers.
- Offline-resilient entitlement checks and technical error translation.

#### 🌐 Website & Direct Distribution
- Synced website with live release APK download (`/downloads/RiderMate-2.0.apk`).
- SHA-256 checksum and exact file size displayed on download portal.

---

### Bug Fixes & Refinements
- Fixed RenderFlex 2.0 pixel overflow in `onboarding_screen.dart` PageView container.
- Cleaned up unconstrained null-aware operators across social test suites.
- Synchronized FastAPI backend endpoints in `backend/app/api/v1/endpoints/friends.py` with Flutter SQLite repository.
- Migrated local database version to 13 with automatic `user_invitations` table creation.
