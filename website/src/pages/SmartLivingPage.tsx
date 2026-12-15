import { useEffect } from 'react';
import { AppDeviceRoadmap, RiderActions } from '../components/SmartLivingSections';

const repository = 'https://github.com/rithwikkr0/Ridermate-2.0';

export function SmartLivingPage() {
  useEffect(() => {
    const previousTitle = document.title;
    document.title = 'Smart Living Round 1 | RiderMate 2.0';
    return () => { document.title = previousTitle; };
  }, []);

  return (
    <article className="mx-auto max-w-6xl space-y-14 px-6 pb-20 pt-32">
      <header className="max-w-3xl">
        <p className="mb-3 font-semibold text-circuitOrange">Smart Living · Round 1</p>
        <h1 className="mb-4 text-4xl font-extrabold tracking-tight sm:text-6xl">The RiderMate 2.0 idea</h1>
        <p className="mb-4 text-lg leading-relaxed text-onSurfaceVariant">
          A missed arrival can go unnoticed when a student, commuter, delivery rider, or solo rider is on the road.
          The Android 2.0.1 release candidate adds an on-device arrival check-in and a way to reach a trusted contact using the Android phone
          the rider already carries and an optional retrofit button for a motorcycle or scooter.
        </p>
        <p className="mb-5 text-sm text-onSurfaceVariant">Hackathon lead Rithwik K R</p>
        <div className="flex flex-wrap gap-x-6 gap-y-2">
          <a className="text-circuitOrange underline underline-offset-4" href={repository}>GitHub repository</a>
        </div>
      </header>
      <RiderActions />
      <AppDeviceRoadmap />
      <section className="glass rounded-2xl p-6" aria-labelledby="failure-handling">
        <h2 id="failure-handling" className="mb-3 text-2xl font-bold">When an alert can’t go through</h2>
        <p className="leading-relaxed text-onSurfaceVariant">
          Remote alerts depend on phone availability, permissions, and connectivity. The candidate shows whether
          a draft opened or a send failed, support alerts without coordinates, and label last-known fixes with their
          timestamps. A button acknowledgement means the phone received the request.
        </p>
      </section>
      <section aria-labelledby="smart-living-fit">
        <h2 id="smart-living-fit" className="mb-4 text-3xl font-bold">Fit for Smart Living</h2>
        <dl className="grid gap-4 sm:grid-cols-2">
          <div className="glass rounded-xl p-5">
            <dt className="font-semibold">Innovation</dt>
            <dd className="mt-1 text-onSurfaceVariant">A glove-friendly retrofit control brings rider-first check-ins and SOS to motorcycles and scooters already on the road.</dd>
          </div>
          <div className="glass rounded-xl p-5">
            <dt className="font-semibold">Mobile relevance</dt>
            <dd className="mt-1 text-onSurfaceVariant">The phone manages contacts, timing, GPS, permissions, and sharing.</dd>
          </div>
          <div className="glass rounded-xl p-5">
            <dt className="font-semibold">Feasibility</dt>
            <dd className="mt-1 text-onSurfaceVariant">Test the Android sharing flow first, then bench-test the hardware on its own.</dd>
          </div>
          <div className="glass rounded-xl p-5">
            <dt className="font-semibold">Real-world impact</dt>
            <dd className="mt-1 text-onSurfaceVariant">A trusted contact can learn that a solo rider is overdue. The pilot will measure completed check-ins and successful alert handoffs.</dd>
          </div>
        </dl>
      </section>
    </article>
  );
}
