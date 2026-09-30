/**
 * RiderMate 2.0 — Central Download & Distribution Configuration
 * 
 * Direct APK hosted on Azure Static Web App (/downloads/RiderMate-2.0.apk)
 */

export interface DownloadConfig {
  appName: string;
  brandTagline: string;
  version: string;
  buildNumber: number;
  commitHash: string;
  releaseTag: string;
  releaseDate: string;
  apkSizeMB: number;
  sha256Checksum: string;
  minAndroidVersion: string;
  activeDistribution: 'github_release' | 'play_store' | 'direct_apk';
  links: {
    githubRelease: string;
    playStore: string;
    directApk: string;
    gitHubRepo: string;
    gitHubReleasePage: string;
  };
  referralBaseUrl: string;
}

export const downloadConfig: DownloadConfig = {
  appName: "RiderMate 2.0",
  brandTagline: "CircuitRider — The High-Performance Motorcycle Cockpit",
  version: "2.2.0",
  buildNumber: 20260930,
  commitHash: "social-repaired",
  releaseTag: "v2.2.0-social-repaired",
  releaseDate: "September 30, 2026",
  apkSizeMB: 73.8,
  sha256Checksum: "7B2858DF8CE178E5CE115D7ABF97DBAB88A13ADC1D2FDA59028869AFF601CDA5",
  minAndroidVersion: "Android 8.0 (Oreo) or higher",
  
  // Hosted direct on the website
  activeDistribution: 'direct_apk',

  links: {
    githubRelease: "/downloads/RiderMate-2.0.apk",
    playStore: "https://play.google.com/store/apps/details?id=com.ridermate.ridermate",
    directApk: "/downloads/RiderMate-2.0.apk",
    gitHubRepo: "https://github.com/rithwikkr0/Ridermate-2.0",
    gitHubReleasePage: "https://github.com/rithwikkr0/Ridermate-2.0/releases",
  },

  referralBaseUrl: "https://green-coast-00868c100.7.azurestaticapps.net/join",
};

export function getActiveDownloadUrl(): string {
  switch (downloadConfig.activeDistribution) {
    case 'play_store':
      return downloadConfig.links.playStore;
    case 'github_release':
      return downloadConfig.links.githubRelease;
    case 'direct_apk':
    default:
      return downloadConfig.links.directApk;
  }
}

export function getDownloadButtonLabel(): string {
  switch (downloadConfig.activeDistribution) {
    case 'play_store':
      return 'Get on Google Play';
    case 'direct_apk':
      return 'Download APK (v2.0.0)';
    case 'github_release':
    default:
      return 'Download Release APK';
  }
}
