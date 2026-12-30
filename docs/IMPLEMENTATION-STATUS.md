# EduSys implementation status

Last reviewed: 2026-12-30

## Delivered in this pass
- Removed the MCQ Maker scope; no MCQ Maker UI or dependency is included.
- Replaced the placeholder dashboard with a staff/student workspace.
- Staff can view student accounts and approve, suspend or restore them (subject to active-staff RLS).
- Staff can create classes and draft online/offline exam records with generated exam codes.
- Staff can upload study materials to private Supabase Storage, then publish/unpublish them.
- Students can see published materials and assigned/visible exam records through the existing RLS model.
- Added responsive workspace styling and a GitHub Actions CI workflow for npm build verification.
- Added private Storage buckets: study-materials (50 MB), question-assets (10 MB), omr-scans (15 MB).
- Added Storage RLS for staff management and student access to published materials / assigned question assets.
- Removed `question_options.is_correct` from the student-readable public table; answer keys remain in private schema.
- Added migration `edusys_private_storage_and_answer_key_hardening`.

## Existing infrastructure
- React + TypeScript + Vite; Vercel deployment target.
- Supabase project: `dilureutxexeikcjntsu`.
- Target scale: 1,200 students, 300 simultaneous online exam users.
- Existing profile roles: student, staff; staff title admin/teacher.
- Core academic, question, exam, online-session, offline OMR, results and materials tables exist with RLS enabled.

## Not yet complete / not verified
1. Online exam delivery: secure question projection, assignment UI, server-side answer validation/grading, autosave/resume, timer enforcement, final submission transaction, published result details.
2. Offline exam: JSON import contract, A-F shuffled sets, print-ready PDF layout and copy count.
3. OMR: Retina scanner is not yet integrated into the React portal; no image-to-database processing, exam-code batch flow, review UI, duplicate handling or verified grading.
4. Basic single-student class enrollment UI is present; bulk import, enrollment editing and transfer workflows remain.
5. Result UI is only a basic listing; detailed result/solution display and safe result access need completion.
6. Storage policies need tests using real student and staff accounts.
7. GitHub Actions build has not yet been observed running; no successful CI run is claimed.
8. Supabase Auth leaked-password protection is still disabled and must be enabled in Auth settings.
9. No end-to-end role test, browser test, OMR physical-sheet calibration or 300-user load test has been run.
10. Vercel environment variables and deployment must be checked in the Vercel project.

## OMR rules
- No QR code on the common OMR sheet.
- Sheet contains roll number, set code and answer bubbles (plus scanner calibration marks).
- Admin supplies exam code when uploading the image batch.
- Unmatched rolls, duplicate sheets and ambiguous marks must enter a manual review queue.
- Publish only after validation and review.
