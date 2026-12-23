# Production Readiness — RiderMate 2.0

## Revenue Module Status
- **Competition Revenue Module**: Confirmed absent from compiled source (`flutter/lib`, `flutter/test`, `backend/app`, `backend/tests`, `flutter/pubspec.yaml`). No revenue card, revenue chart, revenue projection, or RevenueCat SDK dependency is present.
- **Preserved Subscription Preview**: `RiderProScreen` (`/pro`) remains as an honest preview ("Plan preview · subscriptions unavailable in this build").
- **Archived Reference**: Uncompiled `.txt` files remain in `docs/recovery/reference04019749/core/monetization/` solely as historical recovery backup.

## IoT / BLE Handlebar Button Protocol
- **Service UUID**: `90f1a000-4ec0-44eb-8a9a-48d369b8aa00`
- **Event Characteristic UUID**: `90f1a001-4ec0-44eb-8a9a-48d369b8aa00` (9-byte packet: `bytes[0]` = `0x53` SOS / `0x54` Test; `bytes[1..8]` = unique event ID deduplicated up to 128 events)
- **Control Characteristic UUID**: `90f1a002-4ec0-44eb-8a9a-48d369b8aa00`
- **Pairing**: Bonded via `createBond(timeout: 15)`; scan timeout `8s`; `connected` requires both live GATT connection and discovered control characteristic.
- **Hardware Status**: Bench testing against physical ESP32-C3 hardware remains **pending**.

## External Dependencies Blocking Public Release
1. **Emergency Dispatch**: Authorized SMS/WhatsApp provider credentials, dual-SIM behavior testing, and real-world carrier delivery verification.
2. **Weather API**: Live OpenWeatherMap API key (currently defaults to `DEMO_KEY`; `WeatherDetailsScreen` now explicitly displays `'No live API key configured'`).
3. **Maps & Routing**: Review production rate limits/SLA for public Esri basemap tiles and public `router.project-osrm.org` before public scale.
4. **Group Rides**: Multi-device real-time backend WebSocket/sync server & authorization validation across two isolated accounts.
5. **Subscriptions**: RevenueCat / Play Billing sandbox & production product/entitlement setup (if subscriptions are enabled).
6. **Hardware**: Physical ESP32-C3 BLE accessory bench testing and impact/crash false-positive dataset collection.
