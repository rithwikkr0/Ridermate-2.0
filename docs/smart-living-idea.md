# RiderMate 2.0 | Smart Living Round 1

**Hackathon lead** Rithwik K R

## Problem and users

Students, daily commuters, delivery riders, and solo riders on motorcycles or scooters often have to remember to message someone when a ride ends. A delayed arrival may go unnoticed, and reaching for a phone to ask for help can be difficult. RiderMate gives riders a way to check in and to share their location with someone they trust.

## Rider journey and current Android status

1. **Set an arrival check-in (planned).** Before departure, choose a trusted contact and set an expected arrival time. Confirm arrival to close the check-in. If the deadline passes, prompt the rider first. If the rider still does not respond after a grace period, the proposed flow can tell the contact the check-in was missed.
2. **Trigger manual SOS (implemented, device behavior unverified).** The Flutter source has emergency contact management, SOS controls and a cancellable countdown. The activation flow selects the primary or first saved contact and attempts to obtain the phone's location.
3. **Share location (implemented, device behavior unverified).** With coordinates the current code prepares a map link. SMS opens a draft and WhatsApp opens a prefilled link. The rider sends the message in the external app. SOS can also open the phone dialer. The message shows the time it was prepared, while the event stores the fix timestamp separately. Labelling a last-known location with its actual fix time in the outgoing message is a prototype requirement.

| Wider app feature | Status for Round 1 |
| --- | --- |
| Ride tracking and history | Implemented, runtime unverified. Ride recording and history screens exist. |
| Route information | Implemented, runtime unverified. Maps and routing code exist. |
| Road hazard information | Planned. Validate collection and display of actionable road reports. |
| Group rides | Implemented, runtime unverified. Group ride models and controller exist. |
| Nearby assistance | Planned. Validate reliable local assistance listings. |
| Ride insights | Implemented, runtime unverified. Ride summaries and insights screens exist. |
| Digital garage | Vehicle records and service reminders are implemented, runtime unverified. Document expiry reminders are planned. |

## Optional handlebar button (proposed)

Fit a low-cost ESP32-C3 accessory to an existing motorcycle or scooter. It includes Bluetooth Low Energy (BLE), a motion sensor, a glove-friendly SOS button, and a status light. The paired Android phone receives the request, acknowledges it back to the device, and handles GPS and sharing. The light should distinguish a paired device, a request acknowledged by the phone, and a disconnected device. Bench-test first pairing, connection loss, and reconnection. The core phone experience works independently of the accessory.

```mermaid
flowchart LR
    App["Manual SOS in Android app"] --> Phone["Android phone: contacts, GPS and sharing"]
    Button["Optional handlebar button"] -->|Proposed BLE SOS request| Phone
    Phone -->|Proposed button acknowledgement| Button
    Phone -->|Current SMS or WhatsApp draft, rider sends| Contact["Trusted contact"]
    Phone -->|Proposed missed check-in alert| Contact
```

## Experimental on-device AI

Compare a simple rules baseline with a lightweight on-device model using phone acceleration, rotation and GPS speed changes, with optional motion readings from the bike. Use safe recordings and bench tests to check whether the models distinguish ordinary road jolts from events that warrant a check-in. Measure false prompts per riding hour and the proportion of labelled test events missed. A suspected event would prompt the rider and show a cancellation countdown before any contact escalation. The existing experimental crash heuristics do not establish real-world detection accuracy.

## Failure handling to prototype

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

RiderMate 2.0 is an Android app with an optional low-cost Bluetooth button for existing motorcycles and scooters. It helps students, daily commuters, delivery riders, and solo riders tell someone they trust when they arrive or need help.

Before leaving, a rider would choose a trusted contact and set an expected arrival time. If the rider misses the check-in, the app would prompt them first and could notify the contact if they still do not respond. The current manual SOS source prepares a map link when location is available and opens an SMS draft or a prefilled WhatsApp link for the rider to send. The prototype will label last-known fixes with their timestamps. The broader app covers ride tracking and history, routes, group rides, insights, and a digital garage. Road hazard information, nearby assistance, and document reminders are planned.

The proposed handlebar device uses an ESP32-C3, Bluetooth Low Energy, a motion sensor, a glove-friendly button, and a status light. A press requests SOS from the paired phone, which supplies GPS and connectivity. The phone can work on its own. Remote alerts depend on the phone, permissions, and connectivity.

We will first validate contacts, manual SOS, location sharing, and arrival check-ins on Android. Next we will bench-test pairing, button acknowledgement, disconnection, and reconnection. Finally, using safe recordings and bench tests, we will compare simple motion rules with a lightweight on-device model using phone motion and speed changes, with optional bike sensor data. We will measure false alarms and missed events. A suspected event would prompt the rider with time to cancel before escalation. A supervised pilot would use consenting riders and clearly labelled test alerts.
