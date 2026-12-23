# Recovery defects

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

| Area | Observed result | Status | Evidence |
| --- | --- | --- | --- |
| Garage | Invalid year and odometer, corrections and save of zero odometer tested in widget | PASS | verified.jsonl |
| Maps | Both Esri endpoints returned JPEG. Search returned one result. Public route returned 51 points. Desktop network probes only. | PASS | providers.json |
| Groups | Controller lifecycle exercised with local test fixtures. No remote invitation sent. | LOCAL | verified.jsonl |
| SOS | Mock dispatch and cancellation regression suite. No live calls or alerts. | TEST ONLY | verified.jsonl |