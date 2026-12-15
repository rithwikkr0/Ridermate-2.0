import { BellRing, Clock3, MapPin } from 'lucide-react';

const riderActions = [
  {
    icon: Clock3,
    title: 'Set an arrival check-in',
    status: 'Android 2.0.1 · On-device',
    body: 'Pick a trusted contact and expected arrival time. Confirm arrival, extend, or cancel. If you miss your ETA, the app prompts you and offers a missed-check-in SMS draft after five minutes.',
  },
  {
    icon: BellRing,
    title: 'Trigger SOS',
    status: 'Android 2.0.1 · Rider-confirmed',
    body: 'Start from Home or Safety Center, cancel during the countdown, or open the sharing options immediately.',
  },
  {
    icon: MapPin,
    title: 'Share your location',
    status: 'Android 2.0.1 · Rider-confirmed',
    body: 'When coordinates are available, RiderMate prepares a map link. Choose an SMS draft, a WhatsApp chat, or the dialer. You complete the action in the external app.',
  },
];

const widerApp = [
  ['Ride tracking and history', 'Resume an active ride after reopening the app'],
  ['Maps and route information', 'Implemented · Runtime unverified'],
  ['Group ride controls', 'Implemented · Runtime unverified'],
  ['Ride summaries and insights', 'Implemented · Runtime unverified'],
  ['Digital garage and service reminders', 'Enter your vehicle details and track maintenance'],
  ['Road hazards, nearby assistance and document reminders', 'Planned'],
];

export function RiderActions() {
  return (
    <section id="features" className="scroll-mt-24" aria-labelledby="rider-actions">
      <h2 id="rider-actions" className="mb-6 text-3xl font-bold">Three actions for a ride</h2>
      <div className="grid gap-4 md:grid-cols-3">
        {riderActions.map(({ icon: Icon, title, status, body }) => (
          <article key={title} className="glass rounded-2xl p-6">
            <Icon aria-hidden="true" className="mb-4 text-circuitOrange" />
            <h3 className="text-xl font-semibold">{title}</h3>
            <p className="my-2 text-sm text-circuitOrange">{status}</p>
            <p className="leading-relaxed text-onSurfaceVariant">{body}</p>
          </article>
        ))}
      </div>
    </section>
  );
}

export function AppDeviceRoadmap() {
  return (
    <>
      <section aria-labelledby="wider-app">
        <h2 id="wider-app" className="mb-4 text-3xl font-bold">The wider Android app</h2>
        <dl className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {widerApp.map(([feature, status]) => (
            <div key={feature} className="glass rounded-xl p-4">
              <dt className="font-semibold">{feature}</dt>
              <dd className="mt-1 text-sm text-onSurfaceVariant">{status}</dd>
            </div>
          ))}
        </dl>
      </section>
      <div className="grid gap-4 md:grid-cols-2">
        <section className="glass rounded-2xl p-6" aria-labelledby="ble-device">
          <p className="mb-2 text-sm font-semibold text-circuitOrange">Bench prototype · Physical validation pending</p>
          <h2 id="ble-device" className="mb-3 text-2xl font-bold">An optional handlebar SOS button</h2>
          <p className="leading-relaxed text-onSurfaceVariant">
            The bench design pairs an ESP32-C3 over Bluetooth Low Energy and uses
            a glove-friendly button, and a status light. A press requests SOS from the paired phone,
            which supplies GPS and connectivity. The phone experience works on its own.
            The Android app provides pairing, button acknowledgement, a disconnected state, and manual reconnection. Physical testing is pending.
          </p>
        </section>
        <section className="glass rounded-2xl p-6" aria-labelledby="motion-ai">
          <p className="mb-2 text-sm font-semibold text-circuitOrange">Experimental on-device AI</p>
          <h2 id="motion-ai" className="mb-3 text-2xl font-bold">Could this motion warrant a check-in?</h2>
          <p className="leading-relaxed text-onSurfaceVariant">
            Compare simple rules with a lightweight model using phone acceleration, rotation, and GPS speed changes,
            with optional bike sensor data. Use safe recordings and bench tests to measure false alarms and missed events.
            A suspected event would prompt the rider with a cancellation countdown before contact escalation.
          </p>
        </section>
      </div>
      <section aria-labelledby="roadmap">
        <h2 id="roadmap" className="mb-4 text-3xl font-bold">What comes next</h2>
        <ol className="list-decimal space-y-3 pl-6 leading-relaxed text-onSurfaceVariant">
          <li>Run two-phone checks for trusted contacts, location sharing, and message handoff before enabling any automatic delivery.</li>
          <li>Bench-test a physical handlebar button for pairing, acknowledgement, disconnection, reconnection, and locked-phone use.</li>
          <li>Compare the motion model to a rule-based baseline, then run a supervised pilot with consenting riders and labelled test alerts.</li>
        </ol>
      </section>
    </>
  );
}
