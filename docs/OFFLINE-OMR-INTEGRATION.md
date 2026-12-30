# Offline OMR integration contract

## Existing scanner capabilities
The uploaded `retina-omr-grader.html` uses OpenCV.js and a fixed 1600 x 1040 template. It:
- aligns a landscape sheet using four black corner markers;
- reads a six-digit coaching code;
- reads one Set bubble (A-F);
- reads 100 MCQ rows with A-D choices;
- identifies blank, multiple and faint marks;
- grades against an answer key and exports CSV.

## Important gaps before production
- Current scanner processes images in the browser and keeps results in page memory; it does not upload source images or results to Supabase.
- It does not accept an exam code. Add a required admin batch field and associate every image in that upload batch with that exam.
- It must validate that the detected coaching code maps to a student roll in the selected exam's roster.
- The current template's coordinate calibration must be tested against the supplied physical sheet and real scans from multiple phones/scanners.
- Store original image, normalized preview, raw detection, corrected detection, review state and final result separately.
- CSV export is not a substitute for database persistence.

## Required batch workflow
1. Staff selects an existing offline exam and enters/confirms its generated exam code.
2. Staff uploads multiple OMR images.
3. Each image is aligned and scanned.
4. System matches detected roll + set code to the selected exam.
5. Unmatched rolls, duplicate sheets, unreadable set codes and ambiguous bubbles enter a review queue.
6. Staff resolves review items.
7. Server-side grading validates the set-specific answer key and marks.
8. Final results are stored and exposed to the correct student dashboard.

## No-QR rule
Never add a QR-code dependency to the OMR sheet. Exam code is supplied by the administrator at upload time; the sheet itself carries only roll number, set code and answer bubbles (plus the printed coaching code/template marks).
