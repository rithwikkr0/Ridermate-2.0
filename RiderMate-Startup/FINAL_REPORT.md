# AU-TBI handoff · 24 December 2026

## Submission status
Six mentor deliverables are packaged locally. Nothing has been submitted or deployed. The ZIP intentionally skips item 06 until a real demonstration can be recorded. Use the six files for mentorship discussion only. Do not distribute an APK. Technical assurance and the product pitch are separate.

## Financial decision
The 2027 model assumes ₹150,000 opening cash. The no-sales pilot uses it all. The base scenario assumes 20 installations each month from July through December, a ₹3,500 device, ₹500 installation, 5% device refunds, ₹2,750 variable cost per kit and 30 paid monthly accounts at ₹100 for six months. Fixed costs and setup total ₹150,000. Net revenue is ₹477,000 and pre-tax loss is ₹3,000. Break-even requires 123 installations at this subscription level. Confirm quotes, taxes, founder pay, hosting, fees, acquisition, returns, warranty, inventory timing and demand. All four scenarios recalculated in Excel with zero reconciliation differences. Use Assumptions B3 to select a scenario.

## Evidence and limits
- Startup discovery identified the v2.0.1 Android release, two additional Git worktrees, an older checkout with existing edits and two APK downloads. Source changes remain local and uncommitted. See PROJECT_MEMORY.md.
- The survey represents 21 replies, 19 from students. No price validation, purchase orders or reliable estimates of the addressable market. Add the pending Deep Research files under 13_Research_Inputs and recheck claims, dates and pricing.
- The 34-feature audit distinguishes Android implementation from verification. 201 Flutter tests passed and analysis reported no issues in the release checkout. A separate privacy test passed on retry. Both backend checkouts passed 11 tests each with one warning each. These tests do not establish contact delivery, physical Android behavior or production cloud health.
- The safety branch removes the default SOS Firebase upload. Both backends now distinguish storing a record from contacting anyone. Earlier development code also gates demo data and corrects action history. Never use that older direct-call flow for demonstration.
- Both C3 and S3 firmware builds passed and host tests exercised simulated state. Obtain a compatible board, switch, indicators and bench supply, then check acknowledgement, reconnection and power protection. The S3 adds OLED and motion experiments. No flashing or physical tests took place.
- The static website review passed checks at 320, 390, 768 and 1440 pixels. Replace archived screenshots before publication. Live infrastructure was unchanged.
- The editable 150-second video plan needs four genuine clips and eight narration takes. See 08_Demo_Video/Recording_Checklist.md. Use synthetic contacts, intercepted intents and mock location. No real dispatch.
- Before a pilot, test cancellation during GPS lookup, permissions, restart and migrations, offline behavior, Bluetooth loss, rotation, screen readers and stale location. Do not infer crash detection accuracy from motion or a connected call from a dialer.

## File index
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\01_Market_Research\Survey.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\02_Competitor_Analysis\RiderMate_Competitor_Analysis.xlsx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\03_Financial_Analysis\RiderMate_One_Year_Financials.xlsx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\04_Pitch_Deck\RiderMate_Pitch_Deck.pdf
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\04_Pitch_Deck\RiderMate_Pitch_Deck.pptx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\04_Pitch_Deck\RiderMate_Presentation_Speaker_Notes.docx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\04_Pitch_Deck\RiderMate_Presentation_Speaker_Notes.pdf
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\04_Pitch_Deck\story.json
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\05_Product_Documentation\RiderMate_Executive_Summary.docx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\05_Product_Documentation\RiderMate_Executive_Summary.pdf
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\05_Product_Documentation\RiderMate_Product_and_Future_Features.docx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\05_Product_Documentation\RiderMate_Product_and_Future_Features.pdf
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\06_App_Audit\RiderMate_App_Audit.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\06_App_Audit\RiderMate_Feature_Status.xlsx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\06_App_Audit\RiderMate_Known_Issues.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\06_App_Audit\RiderMate_Release_Notes.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\06_App_Audit\Source_inventory.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\07_IoT_Hardware\c3\platformio.ini
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\07_IoT_Hardware\c3\README.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\07_IoT_Hardware\c3\src\ridermate_button.ino
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\07_IoT_Hardware\platformio.ini
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\07_IoT_Hardware\QA.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\07_IoT_Hardware\README.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\07_IoT_Hardware\src\main.cpp
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\07_IoT_Hardware\test.cpp
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\08_Demo_Video\captions.srt
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\08_Demo_Video\Narration.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\08_Demo_Video\Recording_Checklist.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\08_Demo_Video\storyboard.json
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\09_Website\QA.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\09_Website\README.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\09_Website\review\index.html
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\10_Mentor_Meetings\24_December.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\11_Final_Submission\01_RiderMate_Competitor_Analysis.xlsx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\11_Final_Submission\02_RiderMate_One_Year_Financials.xlsx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\11_Final_Submission\03_RiderMate_Product_and_Future_Features.pdf
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\11_Final_Submission\04_RiderMate_Pitch_Deck.pptx
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\11_Final_Submission\05_RiderMate_Pitch_Deck.pdf
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\11_Final_Submission\07_RiderMate_Executive_Summary.pdf
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\12_Test_Reports\RiderMate_2.0_Candidate.apk
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\12_Test_Reports\RiderMate_Test_Report.pdf
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\AGENTS.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\DECISIONS.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\FEATURE_STATUS.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\FINAL_REPORT.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\KNOWN_ISSUES.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\PROJECT_MEMORY.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\RiderMate_AU-TBI_24_Dec_2026.zip
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\SESSION_HANDOFF.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\SOURCE_REGISTER.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\TASK_TRACKER.md
- C:\Users\rithw\OneDrive\Documents\Ridermate 2.0\RiderMate-Startup\12_Test_Reports\RiderMate_2.0_Patched_Candidate.apk

## Release build
The first build failed under Java 25. The process-local Java 21 retry built the patched APK in 751.9 seconds. Android v2 signature verified. SHA-256 37E3E7916609367CD85DE6652A677410803846309642CF7657D16F087DBDA61A. Keep both binaries internal. The file without Patched in its name is the older December 15 archive.

## Emulator smoke
Clean offline install and cold launch reached onboarding. Android System UI showed a not-responding dialog in all three captures. The restart command timed out. Rotation could not be verified. See smoke-retry.log and launch.png, restart.png and rotation.png in 12_Test_Reports. The emulator shut down and the original AVD was preserved.
