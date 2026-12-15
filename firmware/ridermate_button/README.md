# RiderMate ESP32-C3 bench button

Open the sketch in Arduino IDE with the ESP32-C3 board package and NimBLE-Arduino 2.x. Wire a normally open momentary button between GPIO 3 and ground. Connect an external LED and appropriate series resistor to GPIO 4. Confirm pin availability for your board. The IMU is optional and this sketch does not use it.

Pair from RiderMate Safety Settings with one powered button on the bench. Android bonds the device and the app remembers its Bluetooth identity. The prototype uses encrypted Just Works pairing. Pair in a controlled setting because Just Works does not authenticate the peer against an active impersonator.

| GATT item | UUID | Payload |
| --- | --- | --- |
| Service | `90f1a000-4ec0-44eb-8a9a-48d369b8aa00` | Filter scans by this UUID. |
| Event notification | `90f1a001-4ec0-44eb-8a9a-48d369b8aa00` | ASCII `S` (press) or `T` (test) and eight ID bytes. |
| Encrypted control write | `90f1a002-4ec0-44eb-8a9a-48d369b8aa00` | ASCII `A` and the same eight ID bytes to acknowledge, or ASCII `T` to request a test event. |

The event ID is a little-endian 32-bit boot nonce followed by a little-endian 32-bit counter. The firmware retries an unacknowledged event every 400 ms for up to four seconds and drops pending events on disconnect. The phone acknowledges duplicate packets while starting SOS only once for a unique press. A quick LED flash indicates an acknowledgement. A short periodic blink indicates that no encrypted subscription is active. Test replies do not start SOS. An acknowledgement establishes phone receipt only.

Physical tests are pending. Check pairing, manual reconnection, repeated presses, button acknowledgement, denied permissions, and foreground, background, and locked-phone behavior before field use.
