# Device Test Matrix — RiderMate 2.0

| Device | OS / API | Screen | Build Tested | Status | Notes |
| --- | --- | --- | --- | --- | --- |
| `RSCESWNVKN8PGQ6P` (`vivo 1820`) | Android 8.1.0 / API 27 | 720×1520 | `2.0.1+51530218` | PASS (Install & Cold Launch) | In-place upgrade succeeded; `am start -W` OK (`7419 ms`); screenshot captured (`1,853,142` bytes); no `FATAL`/`AndroidRuntime` errors. |
| `V2437` | Android 16 / API 36 | 1080×2408 | `2.0.1+51530215` (prior) | PENDING (`51530218`/`51530219`) | Disconnected via ADB during continuation sessions. Re-run full physical checklist (GPS, BLE, Google chooser, TalkBack, dark/light) when reconnected. |
| `emulator-5562` | Android 16 / API 36 | 320×640 | — | BLOCKED | Package service returned `DEAD_OBJECT` under low host RAM (~1.47 GB free). |

## Verified Automated Coverage (Local)
- `flutter analyze --no-pub`: 0 issues.
- `flutter test --no-pub -j 2`: 329/329 passed prior to calendar/story/weather fixes (re-running now).
- `pytest -q` (`backend/`): 23/23 passed (1 Starlette/anyio deprecation warning).
