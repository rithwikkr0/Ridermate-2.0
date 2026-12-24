# Google Play Sensitive Permissions Audit — RiderMate 2.0

| Permission | Declared | Play Policy Risk | Purpose & Compliant Alternative |
| --- | --- | --- | --- |
| `SEND_SMS` | Yes | HIGH (Restricted) | Direct SMS SOS escalation. Requires Play SMS/Call Log declaration or switch to `sms:` intent fallback when restricted. |
| `CALL_PHONE` | Yes | HIGH (Restricted) | Direct emergency call attempt. Requires justification or `tel:` dialer intent (`ACTION_DIAL`) fallback. |
| `ACCESS_BACKGROUND_LOCATION` | Yes | HIGH (Restricted) | Background ride tracking & safety check-in. Requires prominent in-app disclosure + Play review video. |
| `FOREGROUND_SERVICE_LOCATION` | Yes | MEDIUM | Active ride GPS tracking notification while screen is locked. |
| `BLUETOOTH_SCAN` | Yes (`neverForLocation`) | LOW | ESP32-C3 handlebar button discovery without location inference. |
| `BLUETOOTH_CONNECT` | Yes | LOW | Pairing/connecting bonded ESP32-C3 accessory. |
| `POST_NOTIFICATIONS` | Yes | LOW | Ride status, check-in, and safety notifications (runtime grant on API 33+). |
| `READ_CONTACTS` | Yes | MEDIUM | Optional contact picker import for emergency contacts; can also use system picker intent. |
| `CAMERA` / `RECORD_AUDIO` / `READ_MEDIA_IMAGES` | Yes | MEDIUM | Ride memories photos & voice notes. Request strictly just-in-time. |
| `ACTIVITY_RECOGNITION` | Yes | MEDIUM | Optional motion/crash detection assistance. |
| `READ_PHONE_STATE` | Yes | MEDIUM | Dual-SIM / call state awareness; verify whether strictly required before Play submission. |

## Account Deletion Compliance
- **Cloud**: `DELETE /api/v1/auth/me` added in `backend/app/api/v1/endpoints/auth.py` (clears `referred_by`, deletes authenticated `UserModel` with cascading relations).
- **Local**: `SqliteAuthService.deleteLocalAccount(userId)` deletes user-scoped SQLite tables and the `users` row inside a single transaction.
- **Play Data Safety Requirement**: Public web URL for account deletion request must also be published before Google Play production launch.
