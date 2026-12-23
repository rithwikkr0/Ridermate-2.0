# RiderMate recovery candidate 51530217

**Internal review only. Full parity and public release are not approved.**

# Historical comparison

| Ref | Commit | Library paths | Screens | GoRoute declarations |
| --- | --- | --- | --- | --- |
| 83082d57 | feat: complete feature audit & restoration for auth, RiderMate AI copilot, and navigation | 246 | 80 | 104 |
| 7e2635ff | feat: Google account auto-fill with post-fill editing, 50+ motorcycle catalogue, cinematic onboarding visuals, and 19.5:9 showcase overhaul | 250 | 82 | 106 |
| 04019749 | docs: mark Step 5 (Memory Map) as completed in fix tracker | 261 | 84 | 109 |
| origin/main | fix(docs): resolve Mermaid syntax error in README.md system architecture diagram | 250 | 82 | 106 |
| 0c4b5138 | Publish RiderMate Android 2.0.1 download metadata | 254 | 84 | 108 |
| 215 + RM36 | Working tree | 256 | 84 | 114 |
| Recovery | Working tree | 258 | 86 | 116 |

Local branch review covered 17 refs, reflogs and the empty stash list. GitHub navigation history includes 1fd01dc3 and 83082d57. Antigravity scratch was a Vite project. Both IDE history stores were inventoried. No OneDrive remote revision API was available. Local synced evidence is preserved.

0c4b5138 supplies the pre-simplification Android presentation and recent safety lineage. The original phone screenshots for 206 show the dashboard, five destinations and glossy surfaces. This is supporting design evidence, not proof of the exact source of that binary. Build 215 has the strongest physical storage and no-send evidence. Its changes form the functional base, plus RM-36 from 216. No historical build proved live dispatch or network group sync.


| ID | Area | Cause | Recovery action | Status |
| --- | --- | --- | --- | --- |
| RM-36 | Garage | SnackBar rendered behind Add vehicle dialog | Field-specific scrollable alert above the form. Edit preserves entered values. | Widget test passed |
| R-01 | Navigation | Four destinations and global redirects bypassed the historical experience | Classic capsule and catalog available by default. Restored Home links to Ride hub, Garage, group map, memories and more. | Runtime review required |
| R-02 | Maps | Permission branch replaced the map. Waiting overlay hid tiles until GPS fix. | Always mount FlutterMap. Separate location action. Fit recorded geometry. No GPS marker for default India overview. | Passed provider fixture and HTTP 503 test |
| R-03 | Route planning | Provider error produced invented geometry, 15.4 km and 24 min | Return no routes on failure. Record a distinct outage test. | Pending regression |
| R-04 | Group rides | Ride linked to squads and friends. Group map buried in planner. Default sample invites and friends. | Direct Home, Ride hub and planner access. Use only accepted local friends. Label local session and remove send claim. | No remote transport verified |
| R-05 | Emergency SOS | 215 V2437 in TEST, all automatic channels disabled, no primary, SMS and call permissions denied | Keep production guards, dispatch order and recovery. Add visible test sequence. | Live delivery excluded |
| R-06 | Motion and materials | Opaque GlassCard and simplified Home, buttons, splash and onboarding | Recovered historical blur, gradient buttons, image slides, splash motion and animated deck. | Partial design restoration |
| R-07 | Cross-branch features | 04019749 included Pro and referral handling beyond the Android safety branch | Recovered Pro preview and invitation entry. Original source archived. No billing or cross-account referral writes. | Provider and schema work pending |
| R-08 | Historical prototypes | Legacy features include sample and simulated behavior | Preview badge on coach, awards, statistics and other prototype paths. Full data audit outstanding. | Partial |
| R-09 | Squad codes | Unknown code message hidden under modal | Inline error for blank or unmatched code. Local squad list only. | Runtime review required |

Static analysis passed. Flutter 328 passed, backend pytest 23 passed with one deprecation warning. The initial RM-36 widget double lacked serviceHistory. The corrected double implements service history and challans. An intermediate full run had 326 passes and one routing failure following removal of the invented route. The positive test now injects a controlled OSRM response, retains the original checks and asserts the returned values. A separate 503 test requires an empty route list. No simulated route is used as a production fallback.

The 215 V2437 physical evidence is historical only. Its profile, mock contact, two stored rides, cancelled alert and two interrupted countdowns were verified in the earlier run. The V2437 disconnected before the recovery upgrade. No phone data was cleared. No live SMS, WhatsApp, invites, payments or calls were authorized or tested.


| Area | Observed result | Status | Evidence |
| --- | --- | --- | --- |
| Garage | Invalid year and odometer, corrections and save of zero odometer tested in widget | PASS | verified.jsonl |
| Maps | Both Esri endpoints returned JPEG. Search returned one result. Public route returned 51 points. Desktop network probes only. | PASS | providers.json |
| Groups | Controller lifecycle exercised with local test fixtures. No remote invitation sent. | LOCAL | verified.jsonl |
| SOS | Mock dispatch and cancellation regression suite. No live calls or alerts. | TEST ONLY | verified.jsonl |

| Gate | Assessment |
|---|---|
| Source | Historical Android reference and isolated working copy protected. Remote OneDrive revisions were unavailable. |
| Critical flows | Partial. Public map probes and isolated tests are useful but do not certify live provider, group or emergency delivery. |
| Parity | Partial. Inventory covers 86 screen files, including two additional branch-specific entries. Direct route access alone does not prove every action. |
| Design | Partial. Original assets, capsule and materials restored. Every motion and state still requires visual review. |
| Quality | Automated suite passed. Physical retest, multi-device and hardware verification remain pending. |

Next verify the signed upgrade with the same V2437 on USB. Compare QA Rider, the two rides, mock contact, history and empty garage before and after. Keep test mode on. No downgrade or data clearing. Confirm the Garage error is readable and Edit retains the brand. Test the permission and offline matrix, OS interruption, real BLE accessory, multiple isolated group clients, staging referrals and provider failure before considering distribution.

Build 2.0.1 +51530217. Android package com.ridermate.ridermate. APK verified by apksigner and manifest inspected with aapt. Same signing SHA-256 as installed build 51530215. App Bundle reordered manifest first with all 637 uncompressed entries verified identical. JAR signature verified. Self-signed chain and timestamp warnings retained. No publication or Play install. No change to the database service since 215. A signing match alone cannot establish database compatibility on a phone.

c6ca65674f1ad06156a1777ed198d417c2984f78e7d4ea1e344aedc811327760  RiderMate-Recovery-51530217.aab
468e735059d04223e5d6bc51f8a19378ec5423b78b9116a2bba88ec9dd6c0cfd  RiderMate-Recovery-51530217.apk
