import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';

const baseUrl = process.argv[2] ?? 'https://green-coast-00868c100.7.azurestaticapps.net';
const pages = [
  '/',
  '/smart-living',
  '/download',
  '/join',
  '/privacy',
  '/data-safety',
];
const assets = [
  '/screenshots/cockpit_dashboard.png',
  '/screenshots/navigation_ride.png',
  '/screenshots/squads_community.png',
  '/screenshots/pilot_profile.png',
  '/screenshots/memories_journal.png',
  '/favicon.svg',
];
const apkPath = '/downloads/RiderMate-2.0.apk';
const distribution = JSON.parse(readFileSync(new URL('../src/config/androidDistribution.json', import.meta.url), 'utf8'));
const expectedApkSha = distribution.sha256;

async function verify(path, check) {
  try {
    const response = await fetch(new URL(path, baseUrl), { signal: AbortSignal.timeout(120_000) });
    if (!response.ok) throw new Error('HTTP ' + response.status);
    await check(response);
    console.log('PASS ' + path);
  } catch (error) {
    console.error('FAIL ' + path + ' · ' + error.message);
    process.exitCode = 1;
  }
}

await Promise.all([
  ...pages.map(path => verify(path, async response => {
    const html = await response.text();
    if (!html.includes('id="root"') || !html.includes('/assets/')) {
      throw new Error('Expected the built React app shell');
    }
  })),
  ...assets.map(path => verify(path, async response => {
    if (!response.headers.get('content-type')?.startsWith('image/')) {
      throw new Error('Expected an image');
    }
    await response.body.cancel();
  })),
  verify(apkPath, async response => {
    const hash = createHash('sha256');
    for await (const chunk of response.body) hash.update(chunk);
    if (hash.digest('hex') !== expectedApkSha) throw new Error('APK SHA-256 differs');
  }),
]);
