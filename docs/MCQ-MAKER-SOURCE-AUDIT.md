# MCQ Maker source audit

Source archive: `mcq-bank-studio (1)(1).zip` (43 entries, approximately 1.4 MB).

Verified core files:
- `src/App.tsx` — complete question-authoring UI.
- `src/types/mcq.ts` — canonical `MCQQuestion`, `MCQDatabase`, raw import/export types.
- `src/utils/mathAst.ts` — structured scientific/math parser and renderer utilities.
- `src/utils/mcqStorage.ts` — IndexedDB persistence and legacy localStorage support.
- `src/components/ScientificKeyboard.tsx`, `NaturalMathInput.tsx`, `NaturalMathDisplay.tsx` — scientific input/rendering.
- `src/components/ImageAttachmentField.tsx`, `ExportModal.tsx`, `DatabaseModal.tsx`.
- Original app has local multi-database management and JSON import/export.

Integration decision:
- Do not overwrite EduSys authentication `src/App.tsx`.
- Keep the original MCQ maker as a separately routed staff-only module.
- Preserve original JSON format and math representation.
- The ZIP also contains AI Studio backup text and generated media; these are not blindly copied into the production app.
- Supabase persistence, Storage image migration, class/topic fields, and staff authorization still need implementation and tests.
- This audit is not a claim that the source app has been merged or deployed.
