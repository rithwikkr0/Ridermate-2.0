# RiderMate 2.0 — Marketing & Support Website Documentation

## 1. Overview & Architecture

The RiderMate website is a high-performance single-page web portal designed to serve as the marketing hub, legal privacy compliance endpoint, and direct APK download distribution portal.

### Tech Stack & Rationale

| Layer | Technology | Rationale |
|---|---|---|
| **Framework** | **React 18 + Vite 6** | Ultra-fast build times, modular component hierarchy, and zero runtime overhead for static hosting. |
| **Styling** | **Tailwind CSS 3** | Utility-first styling matching RiderMate's dark glassmorphic design system (`#090A0D` background, `#FF6B00` Circuit Orange). |
| **Scroll Experience** | **HTML5 Canvas + GSAP ScrollTrigger** | Winding mountain road cockpit simulation scrubbing with scroll progress, dynamic speedometer, lean angle indicator, and altitude elevation. |
| **3D Rendering** | **Three.js + React Three Fiber (`@react-three/fiber`, `@react-three/drei`)** | Interactive, GPU-accelerated 3D telemetry cockpit canvas that responds to cursor and orientation. |
| **Routing** | **React Router 7** | Client-side routing with clean URLs and Azure Static Web Apps `staticwebapp.config.json` navigation fallback. |
| **Hosting** | **Azure Static Web Apps (Free Tier)** | Global high-speed CDN, automated SSL certificates, custom domain binding, and zero-cost hosting. |

---

## 2. Pages & Routing Architecture

1. **`/` (Landing Page)** explains the rider actions, app status, optional device and roadmap, and includes a simulated cockpit display.
   **`/smart-living` (Round 1)** is the public idea page. See the [canonical idea brief](smart-living-idea.md).
2. **`/download` (Download Portal)** provides the existing APK, Android sideloading instructions, and the SHA-256 checksum.
3. **`/join` (Referral Route)**: Dynamic referral landing route (`/join?ref=CODE`) highlighting the inviter's referral code with a 1-click copy button and download link.
4. **`/privacy` (Privacy Policy)**: Accessible, plain-language breakdown of permissions, foreground/background location tracking, local-first storage, and account deletion rights.
5. **`/data-safety` (Data Safety Declaration)**: Structured transparency matrix matching the Google Play Console Data Safety form.

---

## 3. Single-Config Switch: GitHub Release ➔ Google Play Store

Release version, build number, asset source, size, and SHA-256 come from `website/src/config/androidDistribution.json`.

The active distribution is the same-origin APK at `/downloads/RiderMate-2.0.apk`.

---

## 4. Automated QA Verification

Run the automated live QA suite anytime with:
```bash
node website/scripts/run_qa_audit.mjs
```
Checks deployed route and image responses and the public APK checksum. Pass a preview or local Vite preview URL as the first argument to test that deployment.

## Deployment

GitHub Actions builds from `website/` and deploys `website/dist/` to Azure Static Web Apps. Pushes to `main` deploy production. Pull requests to `main` deploy previews. Vite copies `website/public/staticwebapp.config.json` into the artifact for direct route access.

The deployment job downloads the published GitHub release asset and verifies the manifest SHA-256 before uploading. The Azure download keeps its original path. For a new version, validate the signed APK, publish the release asset, update the manifest, and verify the preview download before merging.
