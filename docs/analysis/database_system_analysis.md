# Hear Assist Database and System Analysis

## 1) Database overview

Hear Assist uses Supabase Postgres with three relevant domains:

- `public` schema for application business entities.
- `auth` schema (Supabase managed), mainly `auth.users`.
- `storage` schema (Supabase managed), mainly `storage.buckets` and `storage.objects`.

The design centers on `public.lectures` as the core aggregate, with optional normalization tables for transcripts, summaries, artifacts, jobs, shares, and courses.

## 2) Entity inventory (public schema)

### Core entities

- `lectures`
  - Primary key: `id (uuid)`
  - Owner: `user_id -> auth.users.id`
  - Processing fields: `status`, `error_message`, `transcript`, `summary`, `bullet_points`, `key_concepts`, `word_url`
  - Optional classification: `course_id -> courses.id`

- `profiles`
  - Primary key: `user_id -> auth.users.id`
  - User profile metadata, role, onboarding status.

- `user_settings`
  - Primary key: `user_id -> auth.users.id`
  - Theme mode, notification and export preferences.

- `courses`
  - Primary key: `id`
  - Owner: `user_id -> auth.users.id`
  - Unique business key: `(user_id, code, semester)`

### Processing and content entities

- `lecture_artifacts`
  - Primary key: `id`
  - FKs: `lecture_id -> lectures.id`, `user_id -> auth.users.id`
  - Versioned per `(lecture_id, artifact_type, version)`
  - Stores storage path and file metadata.

- `lecture_transcripts`
  - Primary key: `id`
  - FKs: `lecture_id -> lectures.id`, `user_id -> auth.users.id`
  - Versioned per `(lecture_id, version)`
  - Transcript payload with model metadata.

- `lecture_summaries`
  - Primary key: `id`
  - FKs: `lecture_id -> lectures.id`, `user_id -> auth.users.id`
  - Versioned per `(lecture_id, version)`
  - Summary with bullet points and key concepts.

- `processing_jobs`
  - Primary key: `id`
  - FKs: `lecture_id -> lectures.id`, `user_id -> auth.users.id`
  - Job lifecycle: queued/running/completed/failed via `status`, retries, timestamps.

- `lecture_shares`
  - Primary key: `id`
  - FKs: `lecture_id -> lectures.id`, `owner_user_id -> auth.users.id`
  - Share token, expiry, revoke/download controls.

## 3) Auth and storage integration model

### Auth integration

- Every user-owned table is keyed by `auth.users.id` either directly (`profiles`, `user_settings`) or as owner reference (`lectures`, `courses`, etc.).
- Deletion behavior is mostly `ON DELETE CASCADE` to keep data consistent when a user is removed.

### Storage integration

- Bucket: `lectures` (private).
- Path convention:
  - Audio: `lectures/{user_id}/{lecture_id}.mp3`
  - Export: `lectures/{user_id}/{lecture_id}.docx`
- Ownership enforcement in storage policies:
  - `split_part(name, '/', 1) = auth.uid()::text`

## 4) Security model (RLS)

All major `public` tables are protected with Row Level Security and owner-scoped policies:

- Select own rows.
- Insert own rows.
- Update own rows.
- Delete own rows.

Some insert policies include existence checks to ensure child rows can only be inserted for lectures owned by the current authenticated user.

Example pattern used in child tables:

- `auth.uid() = user_id`
- `exists (select 1 from public.lectures l where l.id = lecture_id and l.user_id = auth.uid())`

## 5) Processing lifecycle

1. App inserts a row in `lectures` with processing status.
2. App uploads lecture audio to storage.
3. App calls edge function `process-lecture`.
4. Edge function reads lecture/audio, calls Gemini, builds DOCX.
5. DOCX is uploaded to storage.
6. Lecture row is updated to completed with transcript/summary artifacts.
7. On exception, lecture status is updated to failed with message.

## 6) Data quality and performance notes

- Versioning for transcripts/summaries/artifacts supports regeneration and auditability.
- Indexed access paths:
  - `lectures(user_id, created_at desc)`
  - `lectures(course_id)`
  - child-table indexes on `lecture_id` and `user_id`
  - processing jobs on `(user_id, status)`
- `updated_at` maintenance via shared trigger `set_updated_at`.

## 7) Functional system analysis

### Actors

- Student (primary user)
- System Admin/Operator (platform management)

### Key use cases

- Register/sign-in and account setup.
- Record/upload lecture audio.
- Trigger AI processing.
- View transcript and summary.
- Export/share lecture artifacts.
- Manage profile/settings.

### Functional requirements

- Secure per-user data isolation.
- Reliable lecture processing pipeline.
- Persistent lecture history and metadata.
- Word export availability.
- Basic sharing capability with expirable token.

### Non-functional requirements

- Security: RLS and private storage.
- Scalability: serverless edge processing + normalized schema.
- Reliability: processing status and retries.
- Usability: mobile-first Flutter flow.
- Maintainability: modular schema and feature-based architecture.

## 8) Risks and mitigation

- External AI failure/latency
  - Mitigation: `failed` status + error field + retries in `processing_jobs`.
- Invalid/expired file links
  - Mitigation: storage path as source-of-truth and regenerate signed URLs.
- Policy misconfiguration
  - Mitigation: strict owner predicates and child-table existence checks.

## 9) Recommended next schema improvements

- Add enum types/check constraints for all status/type fields.
- Add soft-delete and audit columns for sensitive entities.
- Add background queue observability tables and metrics views.
- Add materialized views for dashboard analytics.
