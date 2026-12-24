# Android 2.0.1 demo | Recording checklist

The 150-second edit needs four genuine portrait clips and eight spoken takes. Archived UI appears only in internal_preview.jpg. The production path never reads archived images into the rendered timeline.

Use an isolated Android 2.0.1 test build, no SIM, offline, fake dialer, fake SMS handler, blank test profile, synthetic contact and mock location. Block all external dispatch. Hide notifications, identifiers and private addresses. Do not proceed with SOS recording until the fake handlers have been verified. Never use a real contact or call destination.

Record portrait 1080 × 1920 or 1080 × 2400 at 30 fps. Save in media/. Leave a second of stillness at both ends. Use hard cuts within a clip for long waits and retain actual UI outcomes. Do not present cuts as real elapsed timing.

- home.mp4, 18 s. Launch from a clean session, hold home, inspect synthetic emergency contact and location permission.
- cancel.mp4, 20 s. Show controlled SOS entry, countdown, cancellation and return. Verify zero dispatch in test logs independently. If the countdown is absent, revise the storyboard to describe the observed UI.
- draft.mp4, 21 s. Open manual share into a test-only composer. Show recipient and synthetic location or unavailable status, then back out. Never send.
- ride.mp4, 23 s. Begin solo tracking, run a mock route, show timer and distance, stop, save and reopen from history. Preserve the test-location label throughout.
- 01.wav through 08.wav. Record Narration.md in order. Keep each take within its chapter. Match words to verified captures before recording.

## Build and review

Use Python 3 with Pillow and FFmpeg plus FFprobe on PATH. Run python build.py for a storyboard contact sheet, chapter script, caption track and graphics. Edit storyboard.json first. Fields in order are seconds, section, headline, bullets, capture basename, internal archive and voiceover. The script regenerates the text and graphics.

Run python build.py --render only after the clips and takes have passed review. It checks stream durations and orientation, composites clips over clean graphics, normalizes narration, fades chapters and muxes selectable English captions into Review.mp4. The review file cannot overwrite an existing render. Check actual speech timing against the evenly spaced caption cues, adjust timestamps if needed and remux. Enable captions in the player.

Run ffprobe -hide_banner Review.mp4. Confirm 1920 × 1080, 30 fps, approximately 150 seconds, clear audio and subtitles. Watch every cut for hidden PII, clipped UI, false dispatch claims and caption conflicts. Only after review copy as 06_RiderMate_App_Demonstration.mp4 into the mentor package and rebuild its ZIP.

## Physical baseline captured on 22 December

Four genuine clips are available in media/. The SOS options clip stays inside RiderMate. The ride clip records the GPS-disabled error. Raw captures are retained alongside 30 fps edits. Edits trim or hold the last observed frame to fit the allotted time. The storyboard and narration now describe the actual events. Do not present baseline status badges or preview metrics as live data. Eight voice takes remain. Replace the ride clip and update the script if you later capture successful tracking with a mock route.

## Mock GPS ride clip reviewed

The current ride.mp4 supersedes the GPS-disabled ride clip. It shows a stationary Android mock route and the saved 137 m, 29 s entry after cold restart. The edit skips idle time and holds the genuine History frame. No call, message, or community share was performed. The original fallback clip is preserved as ride-gps-disabled-baseline.mp4. The eight narration takes remain outstanding.
