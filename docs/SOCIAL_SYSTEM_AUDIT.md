# RiderMate 2.0 — Social System Audit

**Audit Date**: 2026-09-30  
**Auditor**: Complete automated + manual inspection  
**Branch**: `feature/complete-product-qa`  

---

## SUMMARY

The social system has serious architectural problems across multiple layers. Several features are either **pure in-memory mocks**, **hardcoded stubs**, or **dead code** never wired into production. Below is the definitive status of every component.

---

## 1. UI SCREENS

| Screen | File | Status | Issues |
|--------|------|--------|--------|
| Friends Hub | `friends_home_screen.dart` | **PARTIAL** | Contact sync stub (hardcoded "0 matches"), search results ignore existing relationship status, `_isSearching` never cleared |
| Community User Profile | `community_user_profile_screen.dart` | **PARTIAL** | Safety score hardcoded 98/100, block overflow menu calls `blockUser()` when already blocked, accept request fails silently if `pendingRequests` not pre-loaded |
| Squads & Clubs | `squads_community_screen.dart` | **PARTIAL** | Invite-code join only searches in-memory loaded squads (broken for private squads), navigation via `MaterialPageRoute` (bypasses GoRouter) |
| Squad Details | `squad_details_screen.dart` | **BROKEN** | Hardcoded fallback squad (`'default_squad'` / `'user_default'`) shown when router navigates without squad data, direct repo instantiation bypasses DI, no date picker for ride scheduling |
| Live Group Map | `live_group_map_screen.dart` | **BROKEN** | Hardcoded friends list (`f_rahul`, `f_dhanush`), hardcoded `currentUserId: 'user_active'`, hardcoded form defaults, no real user context injected |
| Social Feed | `social_feed_screen.dart` | **WORKING** | SQLite-backed feed, like/comment/save all functional |
| Invite Landing | `invite_landing_screen.dart` | **PARTIAL** | Deep link handler exists, resolve/redeem logic has UNIQUE constraint crash |
| Notification Center | `notification_center_screen.dart` | **PARTIAL** | Real notification system works, but community-specific notifications go through a mock service that's disconnected |

---

## 2. MODELS

| Model | File | Status | Issues |
|-------|------|--------|--------|
| `FriendshipStatus` enum | `friend_model.dart` | **WORKING** | 7-state, correctly maps from strings |
| `FriendModel` | `friend_model.dart` | **PARTIAL** | `status` field is raw String, never bridged to `FriendshipStatus` enum |
| `FriendRequestModel` | `friend_model.dart` | **PARTIAL** | `fromMap` with `receiverUserMap` populates `senderName`/`senderPhotoUrl` with receiver data (misleading field names) |
| `SquadModel` | `squad_model.dart` | **WORKING** | SQLite-backed, correct |
| `SquadMemberModel` | `squad_model.dart` | **WORKING** | Correct |
| `GroupRideModel` (community) | `squad_model.dart` | **PARTIAL** | Duplicate class conflicts with maps version |
| `GroupRideModel` (maps) | `maps/models/group_ride_model.dart` | **BROKEN** | **NO `toMap()`/`fromMap()`** — zero DB persistence |
| `GroupRideMember` | `maps/models/group_ride_model.dart` | **BROKEN** | JSON serialization exists but never used, no DB storage |
| `GroupRideInvitation` | `maps/models/group_ride_model.dart` | **BROKEN** | No persistence at all |
| `RideClubModel` | `community_models.dart` | **MOCKED** | Legacy mock model — no serialization, superseded by `SquadModel` |
| `ChallengeModel` | `community_models.dart` | **MOCKED** | No serialization/persistence |
| `LeaderboardRankModel` | `community_models.dart` | **PARTIAL** | Computed at runtime from DB query, not persisted independently |
| `AppNotification` | `core/notifications/models/app_notification.dart` | **WORKING** | Full SQLite serialization |
| `NotificationModel` | `mock_data.dart` (legacy) | **MOCKED** | Disconnected from real notification system |

---

## 3. PROVIDERS / CONTROLLERS

| Controller | File | Status | Issues |
|------------|------|--------|--------|
| `CommunityController` | `community_controller.dart` | **PARTIAL** | Correct core logic; `loadSuggestedUsers` doesn't filter friends/blocked; direct DB access for leaderboard/suggested users bypasses repository |
| `GroupRideController` | `maps/controllers/group_ride_controller.dart` | **BROKEN** | **Everything in-memory only** — no DB reads/writes, hardcoded `_initSampleData()` injects fake "Rahul Sharma" invitation every cold start, invitations never reach invitee |
| `NotificationController` | `core/notifications/controllers/notification_controller.dart` | **PARTIAL** | Real notification system, minor race condition on init, falls back to `'user_guest'` before auth completes |

---

## 4. REPOSITORIES

| Repository | File | Status | Issues |
|------------|------|--------|--------|
| `SqliteFriendRepository` | `sqlite_friend_repository.dart` | **WORKING** | N+1 query patterns, `getBlockedUsers` loses block timestamp |
| `SqliteSquadRepository` | `sqlite_squad_repository.dart` | **PARTIAL** | N+1 patterns, `getGroupRides` returns ALL rides with no privacy filter, owner can leave squad with no guard |
| `FriendManagerService` (mock) | `friend_manager_service.dart` | **DEAD CODE** | Never wired into production, entire file is unused mock |
| `MockCommunityRepository` | `community_repository.dart` | **MOCKED** | Only implementation, mock only — clubs/challenges/leaderboard served from mock services |
| `SqlitePostRepository` | `sqlite_post_repository.dart` | **WORKING** | Posts, likes, comments, saves all SQLite-backed |

---

## 5. SQLITE TABLES

| Table | Status | Issues |
|-------|--------|--------|
| `users` | **WORKING** | Correct |
| `friendships` | **WORKING** | Missing UNIQUE(user_id, friend_id) constraint |
| `friend_requests` | **WORKING** | Missing UNIQUE(sender_id, receiver_id) constraint |
| `blocked_users` | **WORKING** | UNIQUE(user_id, blocked_user_id) ✓ |
| `user_invitations` | **BROKEN** | `invite_code UNIQUE` constraint causes `redeemInvite` to crash when trying to insert redeemed record |
| `squads` | **WORKING** | Correct |
| `squad_members` | **WORKING** | UNIQUE(squad_id, user_id) ✓ |
| `group_rides` (community) | **PARTIAL** | Table exists, `SqliteSquadRepository` writes to it — but `GroupRideController` never reads/writes it |
| `group_ride_members` | **PARTIAL** | Same disconnection as above |
| `notifications` | **WORKING** | Full CRUD via `SqliteNotificationRepository` |
| `offline_sync_queue` | **MISSING** | Table created but NO service reads/writes it |
| `live_location_sessions` | **MISSING** | Table created but never used |

---

## 6. CRITICAL BUGS

### 🔴 CRITICAL — Data Loss

1. **`GroupRideController` is 100% in-memory** — all group rides and invitations lost on app restart.
2. **`invitation_service.redeemInvite` UNIQUE constraint crash** — second INSERT on `invite_code` violates UNIQUE constraint; should be an UPDATE.
3. **Hardcoded `currentUserId: 'user_active'`** in `live_group_map_screen.dart` — all group rides attributed to fake user.
4. **Hardcoded friends list** (`f_rahul`, etc.) in `live_group_map_screen.dart` — never reads from real SQLite.
5. **`_initSampleData()` injects fake "Rahul Sharma" invitation** on every cold start.
6. **`/social/squad` GoRoute passes no squad data** → always shows hardcoded `'default_squad'`.
7. **Group ride invitations never reach invitee** — no DB write, no notification, no persistence.

### 🟠 HIGH — Functional Failures

8. **Contact matching stub** — always shows "matched 0 riders", no actual DB lookup.
9. **Block overflow menu calls `blockUser()` when status is `blocked`** (should call `unblockUser()`).
10. **Search results show "Add Friend" regardless of existing relationship** — no status check.
11. **`_isSearching` never set to false after search results return**.
12. **Accept request on profile page fails silently** if `pendingRequests` not pre-loaded.
13. **`getGroupRides` without squadId returns ALL rides** — no privacy filtering.
14. **`loadSuggestedUsers` doesn't filter already-friends or blocked users**.
15. **Safety score hardcoded as `98/100`** for every user.
16. **Google Sign-In failure silently provisions shared fake account** — critical security issue.

### 🟡 MEDIUM — Data Quality

17. **N+1 query patterns** in friend and squad repositories.
18. **`getBlockedUsers` hardcodes `DateTime.now()`** instead of reading actual block timestamp.
19. **`friend_requests` missing UNIQUE(sender_id, receiver_id)** DB constraint.
20. **`community_notification_service.dart` is 100% mock** — community notifications never flow through real system.
21. **`offline_sync_queue` and `live_location_sessions` tables exist but have no consumers**.
22. **`FriendManagerService` dead code** — should be deleted.

---

## 7. REPAIR PLAN

### Phase A — Fix Invitation System (Bug #2)
- Change `redeemInvite` to UPDATE existing invitation row instead of INSERT.
- Add DB-level UNIQUE constraint migration for `friend_requests(sender_id, receiver_id)`.
- Add UNIQUE(user_id, friend_id) to `friendships`.

### Phase B — Fix Group Ride Controller (Bugs #1, #3, #4, #5, #6, #7)
- Delete in-memory-only `GroupRideController`, replace with production version using `SqliteSquadRepository`.
- Remove `_initSampleData()` hardcoded data.
- Fix `live_group_map_screen.dart` to read real user ID from `AuthController`.
- Fix real friends list from `CommunityController.friends`.
- Fix `/social/squad` GoRoute to pass squad data via extra/state.
- Wire group ride invitations through `SqliteSquadRepository` + `NotificationService`.

### Phase C — Fix UI Issues (Bugs #8–#16)
- Fix contact matching to actually query DB.
- Fix block overflow menu action.
- Fix search results to check relationship status.
- Fix `_isSearching` flag.
- Fix accept request on profile to load pending requests first.
- Fix `loadSuggestedUsers` to filter friends and blocked users.

### Phase D — Database Schema Fixes (Bugs #17–#22)
- Add missing UNIQUE constraints via migration v14.
- Fix `redeemInvite` UPDATE strategy.
- Delete `FriendManagerService` dead code.
- Fix `getBlockedUsers` timestamp.

### Phase E — Tests, Build, and Verification
- Update `social_system_test.dart` with 30 real test cases.
- Build release APK.
- Install and smoke test on physical device.
