# EduSys — Education Platform

React + TypeScript + Vite foundation for the coaching-centre education platform.

## Current application features
- Supabase email/password sign-in, student self-registration, and password reset flow.
- New self-registered accounts default to pending approval; the profile trigger assigns the student role. Staff accounts are not self-assignable from the public sign-up form.
- Role-aware staff and student portal shells.

## Current architecture
- Frontend: React, TypeScript, Vite
- Hosting target: Vercel
- Backend/database: Supabase (Auth, PostgreSQL, Storage, Edge Functions)
- Target scale: 1,200 students; 300 concurrent online exam users
- Exam modes: online and offline OMR

## Security
- Only a Supabase publishable key may be used in browser-side environment variables.
- Never commit a Supabase secret/service-role key, database password, or private credential.
- Enforce student/staff access with Supabase Row Level Security (RLS).

## Local development
1. Copy `.env.example` to `.env.local`.
2. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`.
3. Run `npm install`.
4. Run `npm run dev`.
5. Run `npm run build` before deployment.

## Vercel
Import this repository, use the Vite preset, build command `npm run build`, and output directory `dist`. Add the two public Supabase environment variables in Vercel project settings.

## Source integration status
The uploaded MCQ Maker ZIP and Retina OMR grader are source inputs for the next integration stage. They have not yet been merged into this foundation. OMR sheet has no QR code: roll number and set code are read from the common sheet, while the administrator supplies the exam code for each upload batch.
