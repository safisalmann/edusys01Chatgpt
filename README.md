# EduSys — Education Platform

React + TypeScript + Vite application for a coaching-centre education platform.

## Implemented foundation
- Supabase email/password sign-in, student registration and password reset.
- New student accounts default to pending approval; staff accounts are not self-assignable.
- Staff/student workspace with student approval/suspension, class creation, draft exam creation and study-material upload/publishing.
- Private Supabase Storage buckets and role-scoped storage policies.
- Academic, question, online exam, offline OMR, result and learning-material database foundation.

## Project architecture
- Frontend: React, TypeScript, Vite
- Hosting target: Vercel
- Backend/database: Supabase Auth, PostgreSQL, Storage
- Target: 1,200 students; 300 concurrent online exam users
- Exam modes: online and offline OMR
- MCQ Maker: explicitly excluded from this project.

## Security
- Browser uses only `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`.
- Never expose Supabase secret/service-role keys in the frontend.
- Row Level Security is enabled on application tables.
- Correct-answer data is kept in the private schema; `question_options` does not expose correctness flags.
- OMR images and study materials are stored in private buckets.

## Local development
1. Copy `.env.example` to `.env.local`.
2. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`.
3. Run `npm install`.
4. Run `npm run dev`.
5. Run `npm run build`.

## Vercel
Use the Vite preset, build command `npm run build`, output directory `dist`, and add the two public Supabase environment variables.

## Not yet production-ready
Online exam delivery/grading, offline JSON-to-PDF generation, Retina OMR scanner integration and review workflow, full enrollment and result-detail UI, real-account security testing, physical OMR calibration and 300-concurrent load testing remain outstanding. The common OMR sheet has no QR code; the administrator supplies the exam code when uploading a batch.
