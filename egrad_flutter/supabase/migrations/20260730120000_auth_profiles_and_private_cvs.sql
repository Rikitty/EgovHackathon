create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  first_name text,
  last_name text,
  full_name text,
  egov_verified boolean not null default false,
  egov_verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "Users can read their own profile"
on public.profiles;

create policy "Users can read their own profile"
on public.profiles
for select
to authenticated
using ((select auth.uid()) = id);

drop policy if exists "Anonymous users can upload CV PDFs"
on storage.objects;

drop policy if exists "Users can upload their own CV PDFs"
on storage.objects;

drop policy if exists "Users can read their own CV PDFs"
on storage.objects;

drop policy if exists "Users can update their own CV PDFs"
on storage.objects;

drop policy if exists "Users can delete their own CV PDFs"
on storage.objects;

create policy "Users can upload their own CV PDFs"
on storage.objects
for insert
to authenticated
with check (
  bucket_id = 'cv-pdfs'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and lower(storage.extension(name)) = 'pdf'
);

create policy "Users can read their own CV PDFs"
on storage.objects
for select
to authenticated
using (
  bucket_id = 'cv-pdfs'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "Users can update their own CV PDFs"
on storage.objects
for update
to authenticated
using (
  bucket_id = 'cv-pdfs'
  and (storage.foldername(name))[1] = (select auth.uid())::text
)
with check (
  bucket_id = 'cv-pdfs'
  and (storage.foldername(name))[1] = (select auth.uid())::text
  and lower(storage.extension(name)) = 'pdf'
);

create policy "Users can delete their own CV PDFs"
on storage.objects
for delete
to authenticated
using (
  bucket_id = 'cv-pdfs'
  and (storage.foldername(name))[1] = (select auth.uid())::text
);
