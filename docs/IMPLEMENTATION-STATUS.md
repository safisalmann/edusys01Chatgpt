# EduSys implementation status

Reviewed: 2026-12-30

## Implemented in repository
- MCQ Maker intentionally excluded.
- Supabase authentication foundation and staff/student role-aware portal.
- Staff student approval/suspension, class creation and basic class enrollment.
- Private study-material upload, publish/unpublish and signed access.
- Online exam draft creation, basic text MCQ authoring, class assignment, publication guard, student exam start, answer autosave, timer and server-side grading RPCs.
- Online result publication UI.
- Offline exam JSON import RPC for a limited MCQ schema, with four independently shuffled sets A-D and private answer keys.
- Browser print-to-PDF flow for the four offline question sets (A4 portrait print CSS; user chooses Save as PDF).
- OMR image batch upload keyed by the administrator-entered Exam Code.
- OMR CSV handoff: existing Retina OMR grader exports its CSV; portal imports CSV plus corresponding images, matches roll/set, grades against stored A-D answer keys, flags unknown/duplicate rolls and ambiguous marks, and provides manual review and result publication.
- Student published offline OMR result listing.
- Private Storage buckets and role-based Storage policies.
- Database functions use active-staff checks and private answer-key schema.
- GitHub Actions CI workflow configured with npm install (repository does not currently contain package-lock.json).

## Important OMR workflow detail
The uploaded Retina OMR grader source remains a separate browser tool. The portal currently integrates its CSV output with the batch/image storage, grading, review and publication flow; it does **not yet run the image-detection algorithm inside the portal**. CSV columns expected: File, Roll No, Set, Status and Answers (the Retina grader's export contains these). OMR sheet remains QR-free: roll number, set code and answer bubbles; admin enters the Exam Code for the batch.

## Known incomplete / not verified
1. The portal's online question authoring is basic text-only MCQ; question/solution image uploads, scientific keyboard, creative questions, full question-bank taxonomy and bulk question import remain incomplete.
2. Online exam question projection currently includes text/options; image rendering, descriptive question types, server-enforced autosave retry/resume, anti-cheat controls and load handling need further work.
3. Offline JSON importer supports a limited shape: array or {questions:[...]}, question/prompt, A-D options, correctAnswer, explanation and difficulty. Rich metadata, image fields, reference fields and schema validation for all original JSON variants are not yet supported.
4. Offline PDF is generated through browser print-to-PDF, not a server-generated PDF. A4 portrait is styled; legal size, two-sided layout, custom fonts, exact OMR sheet printing and page-count optimization require final layout work.
5. OMR detector is not embedded; portal relies on Retina OMR grader CSV export. Its calibration, image-quality handling and scan results must be tested with real sheets.
6. Manual OMR review supports resolving an image to a student and grading; duplicate/ambiguous edge cases need test data and operational validation.
7. Detailed answer-by-answer student result explanations and solution-image display are not complete.
8. GitHub Actions runs were queued when last checked; no successful build is claimed until a completed run is observed.
9. No real-account end-to-end test, browser test, physical OMR calibration, security penetration test or 300-concurrent-user load test has been performed.
10. Supabase Auth leaked-password protection remains disabled; enable it in Authentication settings before production.
11. Vercel deployment, environment variables and production domain must be verified in the Vercel dashboard.

## Scale target
1,200 total students; 300 simultaneous exam takers. This is a target, not a verified capacity. Load testing and Supabase/Vercel plan review remain required.
