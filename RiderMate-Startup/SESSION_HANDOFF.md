# Next session

Read FINAL_REPORT.md and PROJECT_MEMORY.md. Check git status in both worktrees. Local changes are uncommitted. Do not merge unrelated work or send anything. The December 15 binary predates the privacy fix and is excluded from the ZIP.

## Evidence
Check 12_Test_Reports/tests.log, static.log, api-current.log, api-release.log and privacy-retry.log. Use the latest build log and release notes for current Android status. The first Gradle run failed under JDK 25. Review both firmware QA.md and website QA.md separately. Recalc.txt captures an invalid text-input test. Recalculated.txt contains the valid numeric cases after adding the selector. No physical device certification.

## Reproduction
Run authoring Python scripts with the bundled interpreter from RiderMate-Startup. The scripts are in 12_Test_Reports/authoring. For a fresh deck run build.mjs inside 04_Pitch_Deck with the bundled Node runtime, then axis.py from the startup folder. Export the corrected deck under 04_Pitch_Deck/review through PowerPoint to PDF. Run docs.py and words.ps1 for Word outputs. Rerender with review_pages.py. Inspect every page, then run package_review.py. It copies the reviewed deck and recreates the six-file ZIP. Respect edits in source files and diff against the previous outputs first. Do not rerun builders over founder edits.

The workbook builders are cmp.mjs and fin.mjs. For generated revisions run 12_Test_Reports/check_models.py and authoring/selector.py before packaging. Recheck formulas with 12_Test_Reports/recalc.ps1. Record all changes to the assumptions across the deck, speaker notes, summary and product brief. Add only new supported research from 13_Research_Inputs.

The patched APK built and passed Android v2 signature verification. Offline emulator cold launch reached onboarding, with a System UI ANR. Restart and rotation remain open. Repeat on a dedicated Android test phone.

## Physical Android QA follow-up
ADB returned an empty device list on repeated checks. No physical phone was available for offline launch, restart, SOS cancellation, or recording. The earlier emulator smoke remains partial. The focused Flutter rerun was inconclusive because the compiler could not open its temporary output.dill. The earlier full-suite result still stands. No demo clips or outgoing actions were produced.
