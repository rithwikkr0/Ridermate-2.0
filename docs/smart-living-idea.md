# RiderMate 2.0 | Smart Living Round 1

**Hackathon lead** Rithwik K R

## Problem and users

Students, daily commuters, delivery riders, and solo riders on motorcycles or scooters often have to remember to message someone when a ride ends. A delayed arrival may go unnoticed, and reaching for a phone to ask for help can be difficult. RiderMate gives riders a way to check in and to share their location with someone they trust.

## Rider journey in the Android 2.0.1 release candidate

1. **Set an arrival check-in.** Choose a trusted contact and ETA. The app stores the check-in on the phone and restores it after restart. The rider can confirm arrival, extend the ETA, or cancel. The app shows an overdue check-in when running or on reopen. After a five-minute grace period the rider can open a manual missed-check-in draft. Automatic remote escalation needs an authorized delivery provider.
2. **Trigger manual SOS.** The home and Safety Center entries share a configurable countdown. Choose a channel after the countdown or open the options immediately.
3. **Share location.** The app prepares a Maps pin when a fix is available. Recent last-known fixes include their capture time. SMS and WhatsApp open a prefilled draft or chat, and Call opens the dialer as a separate action. The rider completes sending or calling. Physical Android handoff and recipient delivery still need verification.

| Wider app feature | Status for Round 1 |
| --- | --- |
| Ride tracking and history | Implemented, runtime unverified. The Android app can recover a persisted ride after reopening. |
| Route information | Implemented, runtime unverified. Maps and routing code exist. |
| Road hazard information | Planned. Validate collection and display of actionable road reports. |
| Group rides | Implemented, runtime unverified. Group ride models and controller exist. |
| Nearby assistance | Planned. Validate reliable local assistance listings. |
| Ride insights | Implemented, runtime unverified. Ride summaries and insights screens exist. |
| Digital garage | The garage supports manual vehicle records and service reminders. Document expiry reminders are planned. |

## Optional handlebar button (bench prototype)

Fit a low-cost ESP32-C3 accessory to an existing motorcycle or scooter. The bench version uses Bluetooth Low Energy (BLE), a glove-friendly SOS button, and a status light. An optional motion sensor is planned for later evaluation. The paired Android phone receives the request, acknowledges it back to the device, and handles GPS and sharing. The light should distinguish a paired device, a request acknowledged by the phone, and a disconnected device. The Android candidate and ESP32-C3 bench firmware implement the protocol. Validate pairing, connection loss, acknowledgement and reconnection on physical hardware. The core phone experience works independently of the accessory.

```mermaid
flowchart LR
    App["Manual SOS in Android app"] --> Phone["Android phone: contacts, GPS and sharing"]
    Button["Optional handlebar button"] -->|Proposed BLE SOS request| Phone
    Phone -->|Proposed button acknowledgement| Button
    Phone -->|SMS or WhatsApp draft, rider sends| Contact["Trusted contact"]
    Phone -->|Proposed missed check-in alert| Contact
```

## Experimental on-device AI

Compare a simple rules baseline with a lightweight on-device model using phone acceleration, rotation and GPS speed changes, with optional motion readings from the bike. Use safe recordings and bench tests to check whether the models distinguish ordinary road jolts from events that warrant a check-in. Measure false prompts per riding hour and the proportion of labelled test events missed. A suspected event would prompt the rider and show a cancellation countdown before any contact escalation. The existing experimental crash heuristics do not establish real-world detection accuracy.

## Failure handling and field checks

- **No fresh fix or location permission.** Allow an alert without a location. If a last-known fix is available, show its timestamp and label it as last known.
- **Phone offline or sharing unavailable.** Show whether a draft opened or a send failed, and offer a retry when possible. Remote alerts depend on the phone being available, permissions, and connectivity.
- **Button disconnected or phone unavailable.** Make the disconnected state visible and give no acknowledgement until the phone receives a request. Use the app directly when available.
- **Missed check-in or suspected motion event.** Give the rider time to respond or cancel. Distinguish a missed check-in from a confirmed emergency in any contact message.

## Prototype roadmap

1. Validate trusted contacts, manual SOS, location sharing and arrival check-ins on Android, including permission denial and stale or unavailable fixes.
2. Bench-test BLE pairing, the physical SOS button, acknowledgement, disconnection and reconnection.
3. Evaluate motion-event detection, then run a supervised pilot with consenting riders and clearly labelled test alerts.

## Judging criteria

| Criterion | How RiderMate addresses it |
| --- | --- |
| Innovation | A glove-friendly retrofit control pairs with rider-first check-ins on motorcycles and scooters already on the road. |
| Mobile relevance | The Android phone acts as the hub for trusted contacts, timing, GPS, permissions and sharing. The core flow runs without hardware. |
| Feasibility | Start with the Flutter app and Android sharing intents, then bench-test a small BLE accessory. Evaluate detection separately with recorded data. |
| Real-world impact | Routine check-ins give trusted contacts a clear next step when someone riding alone is overdue. The pilot can measure check-in completion, successful alert handoff, false prompts and missed test events. |

## Paste-ready idea description

RiderMate 2.0 is an Android safety companion and optional Bluetooth button for existing motorcycles and scooters. It helps students, commuters, delivery riders, and solo riders check in when they arrive or reach someone they trust.

In the Android 2.0.1 release candidate, a rider can choose a trusted contact and set an expected arrival time. The phone keeps the check-in after an app restart and lets the rider confirm arrival, extend the time, or cancel. An overdue check-in prompts the rider while the app is running or when it reopens. After a grace period, the rider can open a missed-check-in SMS draft. Automatic contact alerts require an authorized delivery provider.

Manual SOS prepares a Maps pin when a fix is available, labels a recent last-known fix with its capture time, and offers separate SMS, WhatsApp, and dialer actions. The rider completes sending or calling in the external app. Supporting features include ride tracking, navigation, ride insights, community, and the digital garage.

The optional ESP32-C3 bench button uses Bluetooth Low Energy and an LED. The paired phone handles GPS and connectivity. The button can request the same SOS flow and receive a phone acknowledgement. Test messages do not trigger SOS. Hardware, disconnection, background, and locked-phone behavior need physical validation.

Motion detection remains experimental. We will compare a threshold baseline with a lightweight on-device model using phone motion, GPS speed changes, and optional bike IMU readings. We will measure false prompts and missed events on safe recorded data before any supervised pilot or unattended contact escalation.
