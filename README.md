# Hear Assist

Hear Assist is a production-oriented Flutter app for students with hearing difficulties. It records full lectures, uploads audio securely, runs AI transcription/summarization through Supabase Edge Functions, and stores results per user.

## Tech Stack

- Flutter 3.22+ (tested on 3.38.x)
- Riverpod (state management)
- GoRouter (navigation)
- Supabase (Auth, Postgres, Storage, Edge Functions)
- Lottie onboarding animations
- Material 3 with light/dark themes

## Project Structure

```text
lib/
  core/
  features/
    auth/
    onboarding/
    lectures/
    settings/
  shared/
  data/
  domain/
  presentation/
supabase/
  migrations/
  functions/
    _shared/
    process-lecture/
```

## Environment Setup

1. Copy `.env.example` to `.env`.
2. Fill values:

```env
SUPABASE_URL=...
SUPABASE_ANON_KEY=...
SUPABASE_EDGE_FUNCTION=process-lecture
```

3. Install packages:

```bash
flutter pub get
```

4. Run app:

```bash
flutter run
```

## Supabase Setup

### 1) Initialize and link project

```bash
npx supabase login
npx supabase init
npx supabase link --project-ref YOUR_PROJECT_REF
```

### 2) Create migration

```bash
npx supabase migration new create_hear_assist_schema
```

Then paste SQL from:

- `supabase/migrations/20260302011000_create_hear_assist_schema.sql`

Apply migration:

```bash
npx supabase db push
```

### 3) Deploy Edge Function

Set secrets (never hardcode):

```bash
npx supabase secrets set GEMINI_API_KEY=YOUR_GEMINI_API_KEY
npx supabase secrets set SUPABASE_SERVICE_ROLE_KEY=YOUR_SERVICE_ROLE_KEY
```

Deploy function:

```bash
npx supabase functions deploy process-lecture --no-verify-jwt
```

## Storage Bucket

- Bucket: `lectures` (private)
- Path convention:
  - `lectures/{user_id}/{lecture_id}.mp3`
  - `lectures/{user_id}/{lecture_id}.docx`
- Storage RLS policies are included in migration.

## Lecture Processing Flow

1. User records lecture in app.
2. App creates row in `public.lectures` with `processing` status.
3. App uploads audio to Storage.
4. App triggers `process-lecture` edge function.
5. Function transcribes and summarizes using Gemini, creates document, uploads docx.
6. Function updates row with transcript, summary, key concepts, and completion status.

## Production Notes

- Rotate any secrets previously shared in chat before production deployment.
- Keep `service_role` key only in Supabase secrets.
- Keep app-side client to `anon` key only.
- Replace placeholder Lottie files in `assets/lottie/` with final design assets.

## Current Deliverables

- Clean architecture scaffold with feature modules
- Auth + persistent session flow
- 3-page onboarding with Lottie
- Dashboard + recording + detail + settings screens
- Supabase migration with RLS and storage policies
- Gemini edge function template with processing lifecycle
