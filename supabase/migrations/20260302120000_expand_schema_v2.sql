-- Hear Assist schema v2 (non-breaking expansion)
-- Adds normalized domain tables and RLS for production readiness.

-- Shared updated_at trigger helper
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

-- 1) Profiles
create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  avatar_url text,
  role text not null default 'student',
  onboarding_seen boolean not null default false,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists set_profiles_updated_at on public.profiles;
create trigger set_profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;

drop policy if exists "Profiles select own" on public.profiles;
create policy "Profiles select own"
on public.profiles
for select
using (auth.uid() = user_id);

drop policy if exists "Profiles insert own" on public.profiles;
create policy "Profiles insert own"
on public.profiles
for insert
with check (auth.uid() = user_id);

drop policy if exists "Profiles update own" on public.profiles;
create policy "Profiles update own"
on public.profiles
for update
using (auth.uid() = user_id);

-- 2) User settings
create table if not exists public.user_settings (
  user_id uuid primary key references auth.users(id) on delete cascade,
  theme_mode text not null default 'system',
  notifications_enabled boolean not null default true,
  default_export_format text not null default 'docx',
  settings jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists set_user_settings_updated_at on public.user_settings;
create trigger set_user_settings_updated_at
before update on public.user_settings
for each row execute function public.set_updated_at();

alter table public.user_settings enable row level security;

drop policy if exists "Settings select own" on public.user_settings;
create policy "Settings select own"
on public.user_settings
for select
using (auth.uid() = user_id);

drop policy if exists "Settings insert own" on public.user_settings;
create policy "Settings insert own"
on public.user_settings
for insert
with check (auth.uid() = user_id);

drop policy if exists "Settings update own" on public.user_settings;
create policy "Settings update own"
on public.user_settings
for update
using (auth.uid() = user_id);

-- 3) Courses
create table if not exists public.courses (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references auth.users(id) on delete cascade,
  code text not null,
  name text not null,
  professor text,
  semester text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_id, code, semester)
);

drop trigger if exists set_courses_updated_at on public.courses;
create trigger set_courses_updated_at
before update on public.courses
for each row execute function public.set_updated_at();

create index if not exists idx_courses_user_id on public.courses(user_id);

alter table public.courses enable row level security;

drop policy if exists "Courses select own" on public.courses;
create policy "Courses select own"
on public.courses
for select
using (auth.uid() = user_id);

drop policy if exists "Courses insert own" on public.courses;
create policy "Courses insert own"
on public.courses
for insert
with check (auth.uid() = user_id);

drop policy if exists "Courses update own" on public.courses;
create policy "Courses update own"
on public.courses
for update
using (auth.uid() = user_id);

drop policy if exists "Courses delete own" on public.courses;
create policy "Courses delete own"
on public.courses
for delete
using (auth.uid() = user_id);

-- 4) Expand lectures with course link + updated_at
alter table public.lectures
  add column if not exists course_id uuid references public.courses(id) on delete set null,
  add column if not exists updated_at timestamptz not null default now();

drop trigger if exists set_lectures_updated_at on public.lectures;
create trigger set_lectures_updated_at
before update on public.lectures
for each row execute function public.set_updated_at();

create index if not exists idx_lectures_user_id_created_at on public.lectures(user_id, created_at desc);
create index if not exists idx_lectures_course_id on public.lectures(course_id);

-- 5) Lecture artifacts (audio/docx/pdf/future)
create table if not exists public.lecture_artifacts (
  id uuid primary key default uuid_generate_v4(),
  lecture_id uuid not null references public.lectures(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  artifact_type text not null,
  storage_path text not null,
  mime_type text,
  file_size_bytes bigint,
  version integer not null default 1,
  created_at timestamptz not null default now(),
  unique (lecture_id, artifact_type, version)
);

create index if not exists idx_lecture_artifacts_lecture_id on public.lecture_artifacts(lecture_id);
create index if not exists idx_lecture_artifacts_user_id on public.lecture_artifacts(user_id);

alter table public.lecture_artifacts enable row level security;

drop policy if exists "Artifacts select own" on public.lecture_artifacts;
create policy "Artifacts select own"
on public.lecture_artifacts
for select
using (auth.uid() = user_id);

drop policy if exists "Artifacts insert own" on public.lecture_artifacts;
create policy "Artifacts insert own"
on public.lecture_artifacts
for insert
with check (
  auth.uid() = user_id
  and exists (
    select 1
    from public.lectures l
    where l.id = lecture_id and l.user_id = auth.uid()
  )
);

drop policy if exists "Artifacts update own" on public.lecture_artifacts;
create policy "Artifacts update own"
on public.lecture_artifacts
for update
using (auth.uid() = user_id);

drop policy if exists "Artifacts delete own" on public.lecture_artifacts;
create policy "Artifacts delete own"
on public.lecture_artifacts
for delete
using (auth.uid() = user_id);

-- 6) Lecture transcripts (versioned)
create table if not exists public.lecture_transcripts (
  id uuid primary key default uuid_generate_v4(),
  lecture_id uuid not null references public.lectures(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  transcript text not null,
  language text default 'en',
  confidence numeric(5,4),
  model_name text,
  model_version text,
  version integer not null default 1,
  created_at timestamptz not null default now(),
  unique (lecture_id, version)
);

create index if not exists idx_lecture_transcripts_lecture_id on public.lecture_transcripts(lecture_id);
create index if not exists idx_lecture_transcripts_user_id on public.lecture_transcripts(user_id);

alter table public.lecture_transcripts enable row level security;

drop policy if exists "Transcripts select own" on public.lecture_transcripts;
create policy "Transcripts select own"
on public.lecture_transcripts
for select
using (auth.uid() = user_id);

drop policy if exists "Transcripts insert own" on public.lecture_transcripts;
create policy "Transcripts insert own"
on public.lecture_transcripts
for insert
with check (
  auth.uid() = user_id
  and exists (
    select 1
    from public.lectures l
    where l.id = lecture_id and l.user_id = auth.uid()
  )
);

drop policy if exists "Transcripts update own" on public.lecture_transcripts;
create policy "Transcripts update own"
on public.lecture_transcripts
for update
using (auth.uid() = user_id);

drop policy if exists "Transcripts delete own" on public.lecture_transcripts;
create policy "Transcripts delete own"
on public.lecture_transcripts
for delete
using (auth.uid() = user_id);

-- 7) Lecture summaries (structured + versioned)
create table if not exists public.lecture_summaries (
  id uuid primary key default uuid_generate_v4(),
  lecture_id uuid not null references public.lectures(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  summary text not null,
  bullet_points jsonb not null default '[]'::jsonb,
  key_concepts jsonb not null default '[]'::jsonb,
  model_name text,
  model_version text,
  version integer not null default 1,
  created_at timestamptz not null default now(),
  unique (lecture_id, version)
);

create index if not exists idx_lecture_summaries_lecture_id on public.lecture_summaries(lecture_id);
create index if not exists idx_lecture_summaries_user_id on public.lecture_summaries(user_id);

alter table public.lecture_summaries enable row level security;

drop policy if exists "Summaries select own" on public.lecture_summaries;
create policy "Summaries select own"
on public.lecture_summaries
for select
using (auth.uid() = user_id);

drop policy if exists "Summaries insert own" on public.lecture_summaries;
create policy "Summaries insert own"
on public.lecture_summaries
for insert
with check (
  auth.uid() = user_id
  and exists (
    select 1
    from public.lectures l
    where l.id = lecture_id and l.user_id = auth.uid()
  )
);

drop policy if exists "Summaries update own" on public.lecture_summaries;
create policy "Summaries update own"
on public.lecture_summaries
for update
using (auth.uid() = user_id);

drop policy if exists "Summaries delete own" on public.lecture_summaries;
create policy "Summaries delete own"
on public.lecture_summaries
for delete
using (auth.uid() = user_id);

-- 8) Processing jobs (retry/error lifecycle)
create table if not exists public.processing_jobs (
  id uuid primary key default uuid_generate_v4(),
  lecture_id uuid not null references public.lectures(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  status text not null default 'queued',
  retry_count integer not null default 0,
  max_retries integer not null default 3,
  error_message text,
  started_at timestamptz,
  finished_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

drop trigger if exists set_processing_jobs_updated_at on public.processing_jobs;
create trigger set_processing_jobs_updated_at
before update on public.processing_jobs
for each row execute function public.set_updated_at();

create index if not exists idx_processing_jobs_lecture_id on public.processing_jobs(lecture_id);
create index if not exists idx_processing_jobs_user_id_status on public.processing_jobs(user_id, status);

alter table public.processing_jobs enable row level security;

drop policy if exists "Jobs select own" on public.processing_jobs;
create policy "Jobs select own"
on public.processing_jobs
for select
using (auth.uid() = user_id);

drop policy if exists "Jobs insert own" on public.processing_jobs;
create policy "Jobs insert own"
on public.processing_jobs
for insert
with check (
  auth.uid() = user_id
  and exists (
    select 1
    from public.lectures l
    where l.id = lecture_id and l.user_id = auth.uid()
  )
);

drop policy if exists "Jobs update own" on public.processing_jobs;
create policy "Jobs update own"
on public.processing_jobs
for update
using (auth.uid() = user_id);

drop policy if exists "Jobs delete own" on public.processing_jobs;
create policy "Jobs delete own"
on public.processing_jobs
for delete
using (auth.uid() = user_id);

-- 9) Optional lecture shares
create table if not exists public.lecture_shares (
  id uuid primary key default uuid_generate_v4(),
  lecture_id uuid not null references public.lectures(id) on delete cascade,
  owner_user_id uuid not null references auth.users(id) on delete cascade,
  recipient_email text,
  token text not null unique,
  expires_at timestamptz,
  allow_download boolean not null default true,
  created_at timestamptz not null default now(),
  revoked_at timestamptz
);

create index if not exists idx_lecture_shares_lecture_id on public.lecture_shares(lecture_id);
create index if not exists idx_lecture_shares_owner on public.lecture_shares(owner_user_id);

alter table public.lecture_shares enable row level security;

drop policy if exists "Shares owner select own" on public.lecture_shares;
create policy "Shares owner select own"
on public.lecture_shares
for select
using (auth.uid() = owner_user_id);

drop policy if exists "Shares owner insert own" on public.lecture_shares;
create policy "Shares owner insert own"
on public.lecture_shares
for insert
with check (
  auth.uid() = owner_user_id
  and exists (
    select 1
    from public.lectures l
    where l.id = lecture_id and l.user_id = auth.uid()
  )
);

drop policy if exists "Shares owner update own" on public.lecture_shares;
create policy "Shares owner update own"
on public.lecture_shares
for update
using (auth.uid() = owner_user_id);

drop policy if exists "Shares owner delete own" on public.lecture_shares;
create policy "Shares owner delete own"
on public.lecture_shares
for delete
using (auth.uid() = owner_user_id);
