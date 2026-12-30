# EduSys implementation status

Last reviewed: 2026-12-30

## Repository foundation
- React + TypeScript + Vite application scaffold is committed.
- Vercel SPA rewrite is configured.
- Supabase browser client reads only `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`.
- `src/vite-env.d.ts` declares Vite environment types.

## Existing Supabase project audit
Project ref: `dilureutxexeikcjntsu`

Existing public table:
- `profiles` — retain this table; do not recreate it.
- `profiles.id` references `auth.users.id`.
- Existing roles are `student` and `staff`; staff title is `admin` or `teacher`.
- Existing status values: `pending`, `active`, `suspended`.
- RLS is enabled. A SELECT policy lets users read their own profile and active staff read profiles.
- Existing helper: `public.is_active_staff()`.

Existing migration: `20261229122545_auth_profiles`.

## Security audit findings to address before production
- Supabase advisor warns that authenticated users can execute `public.is_active_staff()`, a SECURITY DEFINER function. Review whether it should remain callable as an RPC; the existing profile policy currently depends on it. Do not revoke or replace it without updating and testing that policy.
- Leaked-password protection is disabled in Supabase Auth. Enable it in the Auth dashboard before production.
- New public-schema tables may not be exposed through the Data API by default. Confirm Data API exposure and grants when tables are created.

## Source integration
- MCQ Maker integration is explicitly cancelled by the project owner. Do not include its UI, source, dependencies or routes in EduSys.
- The Retina OMR grader has been inspected. It uses OpenCV.js, four corner markers, six-digit coaching code, Set A-F and 100 answer bubbles. It does not read a QR code.
- The uploaded Retina OMR HTML has been inspected, but the scanner is not yet integrated into the React portal or connected to Supabase Storage/results. Its image calibration needs real-sheet testing.

## Non-negotiable OMR workflow
1. Common OMR sheet contains no QR code.
2. Sheet identifies student by roll number and question set code.
3. Admin supplies the exam code when uploading a batch of OMR sheet images.
4. Scanner must return uncertain/unmatched rolls and ambiguous marks to a manual review queue.
5. Do not publish results until review and duplicate-sheet checks pass.


## Current remaining work (MCQ Maker excluded)
1. Student and class management UI: staff roster, enrollment, roll numbers, approval/suspension.
2. General question bank UI (only if retained as a basic question-bank feature; no MCQ Maker source).
3. Online exam authoring, assignment, student exam screen, autosave, timer and server-side grading.
4. Offline exam JSON import, exam-code generation, shuffled A-F sets and print-ready PDF.
5. OMR batch upload, image storage, scanner integration, roll/set validation, duplicate and ambiguity review queue.
6. Unified online/offline results and student result details.
7. Learning-material upload and class-scoped access.
8. Security tests, storage policies, real student/staff account tests, deployment and 300-concurrent load test.

## Verification notes
- The live database contains the academic, question, exam, online-session, offline-OMR, result and material tables listed above; RLS is enabled.
- Student SELECT access to `public.exam_question_sets` was removed because that table contains an `answer_key` JSON field. Verify student-safe question delivery through a separate projection/RPC before enabling online exams.
- The live database still needs end-to-end role-policy tests, private answer-key management RPCs, Storage buckets/policies and Auth leaked-password protection.
- The dashboard module list no longer advertises MCQ Maker. No module is considered complete until its UI, data flow and role-scoped tests are implemented.
