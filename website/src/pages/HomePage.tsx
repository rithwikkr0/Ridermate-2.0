import { useEffect, useRef, useState } from 'react';
import { ArrowRight, Download } from 'lucide-react';
import { Link } from 'react-router-dom';
import { Hero3DCanvas } from '../components/Hero3DCanvas';
import { AppDeviceRoadmap, RiderActions } from '../components/SmartLivingSections';

export function HomePage() {
  return (
    <>
      <section className="relative isolate flex min-h-[80vh] items-center justify-center overflow-hidden">
        <div aria-hidden="true" className="pointer-events-none absolute inset-0 -z-10 motion-reduce:hidden">
          <Hero3DCanvas />
          <div className="absolute inset-0 z-10 bg-background/65" />
        </div>
        <div className="mx-auto max-w-5xl px-6 pb-16 pt-32 text-center">
          <h1 className="mb-6 text-4xl font-extrabold tracking-tight sm:text-6xl lg:text-7xl">
            Smart ride safety for <span className="gradient-text">everyday commutes.</span>
          </h1>
          <p className="mx-auto mb-8 max-w-2xl text-lg leading-relaxed text-onSurface">
            RiderMate 2.0 is an Android app with an optional Bluetooth button prototype for existing motorcycles and scooters.
            Help someone you trust know when you arrive or need help.
          </p>
          <div className="flex flex-wrap justify-center gap-4">
            <Link to="/smart-living" className="inline-flex items-center gap-2 rounded-xl bg-circuitOrange px-5 py-3 font-bold text-background">
              Smart Living idea <ArrowRight aria-hidden="true" size={18} />
            </Link>
            <Link to="/download" className="glass inline-flex items-center gap-2 rounded-xl px-5 py-3 font-semibold">
              <Download aria-hidden="true" size={18} /> Android download
            </Link>
          </div>
        </div>
      </section>
      <div className="mx-auto max-w-6xl space-y-14 px-6 pb-20">
        <RiderActions />
        <AppDeviceRoadmap />
        <section className="glass flex flex-wrap items-center justify-between gap-6 rounded-2xl p-6" aria-labelledby="demo-heading">
          <div>
            <h2 id="demo-heading" className="mb-2 text-2xl font-bold">Cockpit demo</h2>
            <p className="text-onSurfaceVariant">Simulated speed display from the RiderMate web demo.</p>
          </div>
          <div aria-hidden="true" className="motion-reduce:hidden"><LiveSpeedometer /></div>
        </section>
      </div>
    </>
  );
}



const LiveSpeedometer: React.FC = () => {
  const [speed, setSpeed] = useState(0);
  const targetRef = useRef(0);
  const rafRef = useRef<number>(0);

  useEffect(() => {
    // Simulate a realistic acceleration/deceleration cycle
    const sequence = [0, 40, 80, 120, 140, 120, 80, 60, 90, 110, 130, 100, 60, 0];
    let idx = 0;
    const step = () => {
      targetRef.current = sequence[idx % sequence.length];
      idx++;
    };
    step();
    const interval = setInterval(step, 1200);

    const animate = () => {
      setSpeed(prev => {
        const diff = targetRef.current - prev;
        return prev + diff * 0.06;
      });
      rafRef.current = requestAnimationFrame(animate);
    };
    rafRef.current = requestAnimationFrame(animate);

    return () => {
      clearInterval(interval);
      cancelAnimationFrame(rafRef.current);
    };
  }, []);

  const maxSpeed = 180;
  const angle = (speed / maxSpeed) * 240 - 120; // -120° to +120°
  const cx = 80, cy = 80, r = 60;
  const rad = (a: number) => (a * Math.PI) / 180;
  const arcX = (a: number) => cx + r * Math.cos(rad(a - 90));
  const arcY = (a: number) => cy + r * Math.sin(rad(a - 90));

  // Arc path from -120° to current angle
  const startAngle = -120;
  const endAngle = angle;
  const largeArc = endAngle - startAngle > 180 ? 1 : 0;

  const arcPath = `M ${arcX(startAngle)} ${arcY(startAngle)} A ${r} ${r} 0 ${largeArc} 1 ${arcX(endAngle)} ${arcY(endAngle)}`;

  return (
    <div className="relative w-44 h-44">
      <svg viewBox="0 0 160 160" className="w-full h-full">
        {/* Background circle */}
        <circle cx={cx} cy={cy} r={r} fill="none" stroke="rgba(255,255,255,0.05)" strokeWidth="8" />
        {/* Track arc (full) */}
        <path
          d={`M ${arcX(-120)} ${arcY(-120)} A ${r} ${r} 0 1 1 ${arcX(120)} ${arcY(120)}`}
          fill="none" stroke="rgba(255,107,0,0.1)" strokeWidth="8" strokeLinecap="round"
        />
        {/* Active arc */}
        <path
          d={arcPath}
          fill="none" stroke="#FF6B00" strokeWidth="8" strokeLinecap="round"
          style={{ filter: 'drop-shadow(0 0 6px rgba(255,107,0,0.8))' }}
        />
        {/* Needle */}
        <line
          x1={cx} y1={cy}
          x2={cx + 42 * Math.cos(rad(angle - 90))}
          y2={cy + 42 * Math.sin(rad(angle - 90))}
          stroke="#FF6B00" strokeWidth="2" strokeLinecap="round"
          style={{ filter: 'drop-shadow(0 0 4px rgba(255,107,0,1))', transition: 'x2 0.05s, y2 0.05s' }}
        />
        {/* Center dot */}
        <circle cx={cx} cy={cy} r={5} fill="#FF6B00" />
        <circle cx={cx} cy={cy} r={3} fill="#060709" />

        {/* Speed label */}
        <text x={cx} y={cy + 22} textAnchor="middle" fill="#F2F4F8" fontSize="20" fontWeight="bold" fontFamily="JetBrains Mono, monospace">
          {Math.round(speed)}
        </text>
        <text x={cx} y={cy + 34} textAnchor="middle" fill="#8A9099" fontSize="8" fontFamily="Plus Jakarta Sans, sans-serif">
          km/h
        </text>
      </svg>
    </div>
  );
};
