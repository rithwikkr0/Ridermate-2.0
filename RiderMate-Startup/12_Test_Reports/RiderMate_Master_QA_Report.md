# RiderMate 2.0 master QA report

## Release candidate

RiderMate_2.0_Release_Candidate.apk. Android 2.0.1, build 51530206. Android v2 signature verified. SHA-256 542d4778e124cda15dd95c2e1eb7496cff542dc52ff3c1eaa75c682eae2c391e.

## Physical device

V2437 Android 16, API 36. Portrait 1080x2408, 440 dpi, 100% font scale. The candidate upgraded in place. Offline cold launch and local contact persistence were verified on the earlier patched build. On the connected candidate, cold restart retained the synthetic profile. The final offline run reached Home twice and preserved the synthetic profile after force-stop. Airplane mode, Wi-Fi and mobile data were restored afterward.

## Safety and GPS

The connected retest showed the SOS countdown with the fictional contact. Back returned to Home and it stayed there after expiry. The regression test verified a cancelled record with zero contact attempts. Location-disabled Route Planning displayed an unavailable message with no distance or ETA. An on-device check-in survived a cold restart and showed local arrival confirmation. The final offline run also verified the on-screen Cancel SOS button with the fictional contact. Home remained visible beyond the countdown. No call or message was sent.

## Solo ride with mock GPS

On the stationary phone in airplane mode, the candidate accepted synthetic locations and saved a 46 m ride. After force-stop, the same 2m 11s entry reopened. The save screen falsely claimed sync and displayed placeholder stats. The ride summary also claimed a comparison against five earlier rides. Both issues remain open. The reviewed demo clip shows genuine tracking and saved history after restart with mock GPS labels.

## UI alignment

Resumed at QA-001. Inspected Dashboard, Route Planning, Profile, Journal and Arrival check-in on the phone. Corrected misleading home and maintenance states. Journal and arrival spacing changes passed the device checks.

## Automated checks

203 Flutter tests passed on the final candidate source. The local backend suite passed 11 tests with one dependency warning. Journal layout test passed on the layout changes. Targeted analysis of the layout changes passed.

## Coverage and readiness

83 screen source files and 427 static handler declarations were inventoried. The master tracker contains 679 rows. Counts by recorded status: 655 runtime unverified, 13 pass, 5 fail, 6 fixed and retested. QA-001 remains open for the remaining screens and configurations. The six-file mentor ZIP is unchanged. Confirm remaining physical-device, hardware and provider cases before beta.

## Outstanding checks

The final candidate passed the physical-phone offline checks. Remaining evidence includes Google chooser cancellation on the corrected build, broader layouts and permissions, test-only external dispatch handlers, and physical BLE. Four genuine video clips are available, including the mock-GPS solo ride. The full video also needs eight narration takes.
