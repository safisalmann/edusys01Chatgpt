-- EduSys additive schema draft.
-- REVIEW ONLY: this file has NOT been applied to the hosted database.
-- Existing public.profiles and public.is_active_staff() are intentionally preserved.
-- Apply only after reviewing constraints, RLS, Data API exposure and storage policies.

create extension if not exists pgcrypto;

create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  code text unique,
  academic_year text,
  status text not null default 'active' check (status in ('active','archived')),
  created_at timestamptz not null default now()
);

create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  code text,
  created_at timestamptz not null default now(),
  unique (name, code)
);

create table if not exists public.chapters (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  name text not null,
  sort_order integer not null default 0,
  unique (subject_id, name)
);

create table if not exists public.topics (
  id uuid primary key default gen_random_uuid(),
  chapter_id uuid not null references public.chapters(id) on delete cascade,
  name text not null,
  sort_order integer not null default 0,
  unique (chapter_id, name)
);

create table if not exists public.enrollments (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  class_id uuid not null references public.classes(id) on delete restrict,
  roll_number text not null,
  status text not null default 'active' check (status in ('active','inactive','completed')),
  enrolled_at timestamptz not null default now(),
  unique (class_id, roll_number),
  unique (student_id, class_id)
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  created_by uuid references public.profiles(id) on delete set null,
  question_type text not null default 'mcq' check (question_type in ('mcq','creative','descriptive')),
  prompt text not null,
  subject_id uuid references public.subjects(id) on delete set null,
  chapter_id uuid references public.chapters(id) on delete set null,
  topic_id uuid references public.topics(id) on delete set null,
  question_image_path text,
  explanation text,
  explanation_image_path text,
  difficulty text check (difficulty in ('E','M','H')),
  importance text check (importance in ('Y','N')),
  references_json jsonb not null default '[]'::jsonb,
  source_schema_version integer not null default 1,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.question_options (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions(id) on delete cascade,
  option_key text not null check (option_key in ('A','B','C','D')),
  option_text text not null,
  is_correct boolean not null default false,
  unique (question_id, option_key)
);

create table if not exists public.exams (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  exam_code text unique,
  exam_mode text not null check (exam_mode in ('online','offline')),
  class_id uuid references public.classes(id) on delete set null,
  status text not null default 'draft' check (status in ('draft','scheduled','live','processing','published','completed','cancelled')),
  starts_at timestamptz,
  ends_at timestamptz,
  duration_minutes integer check (duration_minutes is null or duration_minutes > 0),
  marks_per_correct numeric(8,2) not null default 1,
  negative_marks numeric(8,2) not null default 0,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table if not exists public.exam_questions (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  question_id uuid not null references public.questions(id) on delete restrict,
  question_number integer not null check (question_number > 0),
  marks numeric(8,2) not null default 1,
  negative_marks numeric(8,2) not null default 0,
  unique (exam_id, question_number),
  unique (exam_id, question_id)
);

create table if not exists public.exam_question_sets (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  set_code text not null,
  question_order jsonb not null,
  answer_key jsonb not null,
  created_at timestamptz not null default now(),
  unique (exam_id, set_code)
);

create table if not exists public.exam_assignments (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  set_code text,
  assigned_at timestamptz not null default now(),
  unique (exam_id, student_id)
);

create table if not exists public.exam_sessions (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  student_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'in_progress' check (status in ('in_progress','submitted','expired','void')),
  started_at timestamptz not null default now(),
  submitted_at timestamptz,
  last_saved_at timestamptz,
  unique (exam_id, student_id)
);

create table if not exists public.student_answers (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.exam_sessions(id) on delete cascade,
  exam_question_id uuid not null references public.exam_questions(id) on delete cascade,
  selected_option text check (selected_option in ('A','B','C','D')),
  answered_at timestamptz not null default now(),
  unique (session_id, exam_question_id)
);

create table if not exists public.exam_submissions (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null unique references public.exam_sessions(id) on delete cascade,
  total_marks numeric(10,2) not null default 0,
  correct_count integer not null default 0,
  incorrect_count integer not null default 0,
  skipped_count integer not null default 0,
  result_payload jsonb not null default '{}'::jsonb,
  published_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.offline_omr_batches (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.exams(id) on delete cascade,
  exam_code text not null,
  uploaded_by uuid references public.profiles(id) on delete set null,
  status text not null default 'uploaded' check (status in ('uploaded','scanning','review','graded','published','failed')),
  uploaded_at timestamptz not null default now()
);

create table if not exists public.omr_images (
  id uuid primary key default gen_random_uuid(),
  batch_id uuid not null references public.offline_omr_batches(id) on delete cascade,
  storage_path text not null,
  detected_roll text,
  detected_set text,
  scan_status text not null default 'pending' check (scan_status in ('pending','scanned','review','failed','accepted')),
  detection_payload jsonb not null default '{}'::jsonb,
  reviewed_by uuid references public.profiles(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.omr_scan_results (
  id uuid primary key default gen_random_uuid(),
  omr_image_id uuid not null unique references public.omr_images(id) on delete cascade,
  student_id uuid references public.profiles(id) on delete set null,
  set_code text,
  total_marks numeric(10,2),
  correct_count integer not null default 0,
  incorrect_count integer not null default 0,
  skipped_count integer not null default 0,
  multiple_count integer not null default 0,
  result_status text not null default 'pending' check (result_status in ('pending','review','final','published','rejected')),
  created_at timestamptz not null default now()
);

create table if not exists public.omr_answers (
  id uuid primary key default gen_random_uuid(),
  scan_result_id uuid not null references public.omr_scan_results(id) on delete cascade,
  question_number integer not null check (question_number > 0),
  detected_answer text,
  answer_status text not null default 'normal' check (answer_status in ('normal','blank','multiple','faint','corrected')),
  corrected_answer text check (corrected_answer in ('A','B','C','D')),
  unique (scan_result_id, question_number)
);

create table if not exists public.omr_review_queue (
  id uuid primary key default gen_random_uuid(),
  omr_image_id uuid not null unique references public.omr_images(id) on delete cascade,
  reason text not null,
  suggested_student_id uuid references public.profiles(id) on delete set null,
  resolved_student_id uuid references public.profiles(id) on delete set null,
  resolution_note text,
  resolved_by uuid references public.profiles(id) on delete set null,
  resolved_at timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists public.study_materials (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text,
  class_id uuid references public.classes(id) on delete set null,
  subject_id uuid references public.subjects(id) on delete set null,
  storage_path text not null,
  uploaded_by uuid references public.profiles(id) on delete set null,
  is_published boolean not null default false,
  created_at timestamptz not null default now()
);

create index if not exists idx_enrollments_student on public.enrollments(student_id);
create index if not exists idx_questions_subject_chapter on public.questions(subject_id, chapter_id);
create index if not exists idx_exam_assignments_student on public.exam_assignments(student_id, exam_id);
create index if not exists idx_exam_sessions_student on public.exam_sessions(student_id, status);
create index if not exists idx_student_answers_session on public.student_answers(session_id);
create index if not exists idx_omr_batches_exam on public.offline_omr_batches(exam_id, status);
create index if not exists idx_omr_images_batch on public.omr_images(batch_id, scan_status);
create index if not exists idx_omr_results_student on public.omr_scan_results(student_id, result_status);

-- Enable RLS on every new table. Policies must be added after the access matrix is approved.
alter table public.classes enable row level security;
alter table public.subjects enable row level security;
alter table public.chapters enable row level security;
alter table public.topics enable row level security;
alter table public.enrollments enable row level security;
alter table public.questions enable row level security;
alter table public.question_options enable row level security;
alter table public.exams enable row level security;
alter table public.exam_questions enable row level security;
alter table public.exam_question_sets enable row level security;
alter table public.exam_assignments enable row level security;
alter table public.exam_sessions enable row level security;
alter table public.student_answers enable row level security;
alter table public.exam_submissions enable row level security;
alter table public.offline_omr_batches enable row level security;
alter table public.omr_images enable row level security;
alter table public.omr_scan_results enable row level security;
alter table public.omr_answers enable row level security;
alter table public.omr_review_queue enable row level security;
alter table public.study_materials enable row level security;

-- Deliberately no permissive policies in this draft: tables remain inaccessible
-- until the role-by-role policy matrix and storage policies are added and tested.
