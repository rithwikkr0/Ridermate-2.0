# RiderMate 2.0 — Security & Privacy Architecture

## 1. Zero Hardcoded Secrets Policy
- **No Private Keys Committed:** All sensitive keys, API credentials, and keystore passwords are strictly excluded via `.gitignore` and injected via compile-time `--dart-define` flags or environment variables.
- **Auditing:** Continuous static analysis audits ensure no production keys exist in cleartext in repository files.

---

## 2. Authentication & Credential Storage
- **Salted Hash Storage:** User passwords stored in local SQLite are hashed using SHA-256 with a unique cryptographic salt per user (`<salt>:<hash>`).
- **No Cleartext Credentials:** Passwords are never logged or stored in plain text.
- **Session Isolation:** Switching accounts triggers complete controller and repository cache invalidation to prevent session leakage.

---

## 3. Data Privacy & Local Persistence
- **Offline-First Storage:** User telemetry, ride coordinates, emergency contacts, and vehicle information remain on the device by default.
- **Privacy Controls on Posts:**
  - `Private`: Only visible to author.
  - `Friends`: Only visible to accepted mutual friends.
  - `Public`: Visible to non-blocked riders.
- **Moderation & Blocking:** Blocking a rider instantly severs friendships, terminates pending requests, and filters out content in both directions across search and feeds.

---

## 4. Life-Critical Safety Protection
- **No Paywalls on Safety:** SOS countdown, crash detection alerts, emergency contact dispatch, and GPS emergency broadcast will **never be gated by paywalls or subscriptions**.
- **Contact Confidentiality:** Emergency contacts stored on device are accessed only during verified SOS triggers.

---

## 5. Vulnerability Reporting
To report security vulnerabilities or data isolation concerns, please contact the maintainers via GitHub Issues or security advisory.
