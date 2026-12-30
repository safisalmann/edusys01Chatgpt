# EduSys — Education Platform

React + TypeScript + Vite application for a coaching-centre education platform.

## Current implementation
- Supabase email/password authentication; student accounts require staff approval.
- Staff/student portal with student approvals, classes and class enrollment.
- Private study-material upload, publishing and signed file access.
- Basic online MCQ question authoring, class assignment, guarded exam publishing, student exam sessions, autosave and server-side grading.
- Offline JSON import for a limited MCQ schema, four shuffled sets A–D and browser print-to-PDF.
- OMR image batches linked by the administrator-entered Exam Code, CSV import from the existing Retina OMR grader, server-side grading, manual review and result publication.
- Student view for published online and offline results.
- MCQ Maker intentionally excluded.

## Stack and target
- Frontend: React, TypeScript, Vite
- Hosting target: Vercel
- Backend: Supabase Auth, PostgreSQL and Storage
- Scale target: 1,200 students / 300 concurrent exam users (not yet load-tested)

## Setup
1. Copy `.env.example` to `.env.local`.
2. Set `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY`.
3. Run `npm install`.
4. Run `npm run dev`.
5. Run `npm run build`.

Vercel build command: `npm run build`; output directory: `dist`. Add both public Supabase environment variables in Vercel.

## OMR workflow
The common OMR sheet has no QR code: it uses roll number, set code and answer bubbles. Admin supplies the Exam Code when creating an image batch. The portal currently consumes the CSV exported by the separately run Retina OMR grader together with the original sheet images; it does not yet run the detector algorithm internally.

## Remaining before production
- Full rich question bank (images, scientific input, metadata, creative questions, bulk import).
- Full online question image/solution rendering, detailed result explanations and edge-case exam resume.
- Complete offline JSON schema compatibility, polished legal/A4 duplex PDF templates and actual OMR sheet generation.
- In-portal Retina image detection, calibration and real-sheet validation.
- Auth leaked-password protection, real-user security tests, browser end-to-end tests and 300-user load testing.
- Verify Vercel environment variables and deployment.
- GitHub Actions build is configured; wait for a completed successful run before treating the build as verified.
