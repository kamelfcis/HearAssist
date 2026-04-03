-- Enable UUID extension
create extension if not exists "uuid-ossp";

-- Lectures table
create table if not exists public.lectures (
    id uuid primary key default uuid_generate_v4(),
    user_id uuid references auth.users(id) on delete cascade,
    title text not null,
    audio_url text not null,
    transcript text,
    summary text,
    word_url text,
    duration integer,
    status text default 'processing',
    bullet_points jsonb not null default '[]'::jsonb,
    key_concepts jsonb not null default '[]'::jsonb,
    error_message text,
    created_at timestamp with time zone default now()
);

-- Row Level Security
alter table public.lectures enable row level security;

-- Policy: users can view only their lectures
drop policy if exists "Users can view own lectures" on public.lectures;
create policy "Users can view own lectures"
on public.lectures
for select
using (auth.uid() = user_id);

drop policy if exists "Users can insert own lectures" on public.lectures;
create policy "Users can insert own lectures"
on public.lectures
for insert
with check (auth.uid() = user_id);

drop policy if exists "Users can update own lectures" on public.lectures;
create policy "Users can update own lectures"
on public.lectures
for update
using (auth.uid() = user_id);

drop policy if exists "Users can delete own lectures" on public.lectures;
create policy "Users can delete own lectures"
on public.lectures
for delete
using (auth.uid() = user_id);

-- Optional RPC used by app settings "delete account".
create or replace function public.delete_current_user()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  delete from public.lectures where user_id = auth.uid();
end;
$$;

revoke all on function public.delete_current_user() from public;
grant execute on function public.delete_current_user() to authenticated;

-- Storage bucket setup
insert into storage.buckets (id, name, public)
values ('lectures', 'lectures', false)
on conflict (id) do nothing;

-- Storage object policies with user-scoped folders:
-- lectures/{user_id}/{lecture_id}.mp3
-- lectures/{user_id}/{lecture_id}.docx
drop policy if exists "Users can upload own lecture files" on storage.objects;
create policy "Users can upload own lecture files"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'lectures'
  and split_part(name, '/', 1) = auth.uid()::text
);

drop policy if exists "Users can read own lecture files" on storage.objects;
create policy "Users can read own lecture files"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'lectures'
  and split_part(name, '/', 1) = auth.uid()::text
);

drop policy if exists "Users can update own lecture files" on storage.objects;
create policy "Users can update own lecture files"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'lectures'
  and split_part(name, '/', 1) = auth.uid()::text
);

drop policy if exists "Users can delete own lecture files" on storage.objects;
create policy "Users can delete own lecture files"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'lectures'
  and split_part(name, '/', 1) = auth.uid()::text
);
