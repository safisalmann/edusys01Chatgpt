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
- The MCQ Maker ZIP has been inspected. It is a React/TypeScript MCQ authoring app with scientific keyboard, structured math editor, question images, seven reference slots, IndexedDB persistence and JSON import/export.
- The Retina OMR grader has been inspected. It uses OpenCV.js, four corner markers, six-digit coaching code, Set A-F and 100 answer bubbles. It does not read a QR code.
- The original MCQ and OMR source files are not yet merged into this repository. Keep this status accurate until they are actually committed and tested.

## Non-negotiable OMR workflow
1. Common OMR sheet contains no QR code.
2. Sheet identifies student by roll number and question set code.
3. Admin supplies the exam code when uploading a batch of OMR sheet images.
4. Scanner must return uncertain/unmatched rolls and ambiguous marks to a manual review queue.
5. Do not publish results until review and duplicate-sheet checks pass.
