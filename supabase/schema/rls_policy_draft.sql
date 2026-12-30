-- EduSys RLS policy draft. NOT APPLIED.
-- Run only after reviewing the data-access matrix and testing with student/staff test accounts.
-- Existing public.is_active_staff() checks profiles.role='staff' and status='active'.

-- Staff (admin + teacher) can manage academic and examination records.
do $$
declare
  t text;
begin
  foreach t in array array[
    'classes','subjects','chapters','topics','enrollments','questions',
    'question_options','exams','exam_questions','exam_question_sets',
    'exam_assignments','exam_sessions','student_answers','exam_submissions',
    'offline_omr_batches','omr_images','omr_scan_results','omr_answers',
    'omr_review_queue','study_materials'
  ] loop
    execute format(
      'create policy %I on public.%I for all to authenticated using ((select public.is_active_staff())) with check ((select public.is_active_staff()))',
      'staff_manage_' || t, t
    );
  end loop;
end $$;

-- Student reads are ownership/assignment scoped. Staff policies above remain separate.
create policy "student_read_own_enrollment"
on public.enrollments for select to authenticated
using (student_id = (select auth.uid()));

create policy "student_read_enrolled_class"
on public.classes for select to authenticated
using (exists (
  select 1 from public.enrollments e
  where e.class_id = classes.id
    and e.student_id = (select auth.uid())
    and e.status = 'active'
));

create policy "student_read_subjects"
on public.subjects for select to authenticated
using (exists (
  select 1
  from public.enrollments e
  join public.classes c on c.id = e.class_id
  where e.student_id = (select auth.uid()) and e.status = 'active' and c.status = 'active'
));

create policy "student_read_chapters"
on public.chapters for select to authenticated
using (exists (
  select 1 from public.subjects s where s.id = chapters.subject_id
));

create policy "student_read_topics"
on public.topics for select to authenticated
using (exists (
  select 1 from public.chapters c where c.id = topics.chapter_id
));

create policy "student_read_assigned_exams"
on public.exams for select to authenticated
using (exists (
  select 1 from public.exam_assignments a
  where a.exam_id = exams.id and a.student_id = (select auth.uid())
));

create policy "student_read_assigned_exam_questions"
on public.exam_questions for select to authenticated
using (exists (
  select 1 from public.exam_assignments a
  where a.exam_id = exam_questions.exam_id and a.student_id = (select auth.uid())
));

create policy "student_read_assigned_question_sets"
on public.exam_question_sets for select to authenticated
using (exists (
  select 1 from public.exam_assignments a
  where a.exam_id = exam_question_sets.exam_id and a.student_id = (select auth.uid())
));

create policy "student_read_own_assignments"
on public.exam_assignments for select to authenticated
using (student_id = (select auth.uid()));

create policy "student_read_own_sessions"
on public.exam_sessions for select to authenticated
using (student_id = (select auth.uid()));

create policy "student_start_own_assigned_session"
on public.exam_sessions for insert to authenticated
with check (
  student_id = (select auth.uid())
  and exists (
    select 1 from public.exam_assignments a
    where a.exam_id = exam_sessions.exam_id and a.student_id = (select auth.uid())
  )
);

create policy "student_update_own_in_progress_session"
on public.exam_sessions for update to authenticated
using (student_id = (select auth.uid()) and status = 'in_progress')
with check (student_id = (select auth.uid()));

create policy "student_read_own_answers"
on public.student_answers for select to authenticated
using (exists (
  select 1 from public.exam_sessions s
  where s.id = student_answers.session_id and s.student_id = (select auth.uid())
));

create policy "student_write_own_in_progress_answers"
on public.student_answers for insert to authenticated
with check (exists (
  select 1 from public.exam_sessions s
  where s.id = student_answers.session_id
    and s.student_id = (select auth.uid())
    and s.status = 'in_progress'
));

create policy "student_update_own_in_progress_answers"
on public.student_answers for update to authenticated
using (exists (
  select 1 from public.exam_sessions s
  where s.id = student_answers.session_id
    and s.student_id = (select auth.uid())
    and s.status = 'in_progress'
))
with check (exists (
  select 1 from public.exam_sessions s
  where s.id = student_answers.session_id
    and s.student_id = (select auth.uid())
    and s.status = 'in_progress'
));

create policy "student_read_own_online_results"
on public.exam_submissions for select to authenticated
using (exists (
  select 1 from public.exam_sessions s
  where s.id = exam_submissions.session_id and s.student_id = (select auth.uid())
));

create policy "student_read_own_published_omr_results"
on public.omr_scan_results for select to authenticated
using (student_id = (select auth.uid()) and result_status = 'published');

create policy "student_read_own_published_omr_answers"
on public.omr_answers for select to authenticated
using (exists (
  select 1 from public.omr_scan_results r
  where r.id = omr_answers.scan_result_id
    and r.student_id = (select auth.uid())
    and r.result_status = 'published'
));

create policy "student_read_published_materials"
on public.study_materials for select to authenticated
using (
  is_published = true
  and (
    class_id is null
    or exists (
      select 1 from public.enrollments e
      where e.class_id = study_materials.class_id
        and e.student_id = (select auth.uid())
        and e.status = 'active'
    )
  )
);

-- Important review notes:
-- 1. Do not grant anon access to these tables.
-- 2. Confirm Data API exposure and explicit grants separately for this project.
-- 3. Keep answer keys inaccessible to students during an active exam. The simple
--    exam_question_sets policy above is a design placeholder: production must split
--    student-safe question order from private answer keys (or serve keys only through
--    a server-side grading function).
-- 4. Test UPDATE policies with both USING and WITH CHECK, plus exam submission race cases.
-- 5. Add Storage bucket policies before uploading student/question/OMR images.
