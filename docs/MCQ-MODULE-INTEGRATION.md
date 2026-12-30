# MCQ Maker integration contract

## Source app audit
The uploaded archive contains a React + TypeScript MCQ maker. Its core types are in `src/types/mcq.ts` and include:
- `MCQQuestion`: question text, A-D options, correct answer, subject, chapter, subChapter, up to seven references, explanation, optional question/explanation images, difficulty, importance flags, completion state and updated timestamp.
- `MCQDatabase`: id, code, name, optional description, creation timestamp and questions.
- Scientific notation is stored as structured markup in text fields and rendered by the Natural Math components.
- Existing persistence is browser IndexedDB with a localStorage fallback. It is not yet Supabase persistence.

## Integration requirements
- Preserve the existing question schema and import/export compatibility.
- Add class and topic metadata without breaking existing JSON exports.
- Preserve question images and solution images; move large images to Supabase Storage during server import, not into public Git commits.
- Staff-only question authoring: admin and teacher.
- Student-facing question and solution access must be controlled by exam/material access rules.
- Keep the question maker independent from the Offline Exam question maker where the product specification requires a separate workflow.

## Before merge
1. Import the complete original source tree, excluding AI Studio backup dumps and generated media that are not runtime dependencies.
2. Reconcile Vite/Tailwind dependency versions with the main app.
3. Add automated JSON round-trip tests using the original export format.
4. Verify scientific keyboard, image attachment, question editing, database switching, JSON import and JSON export.
5. Replace IndexedDB-only persistence with an adapter that supports Supabase while retaining local draft recovery.
