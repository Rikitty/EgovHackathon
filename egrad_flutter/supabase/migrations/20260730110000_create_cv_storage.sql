-- Private bucket for CV PDFs. Files are not publicly readable.
insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'cv-pdfs',
  'cv-pdfs',
  false,
  5242880,
  array['application/pdf']
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Anonymous users can upload CV PDFs"
on storage.objects;

create policy "Anonymous users can upload CV PDFs"
on storage.objects
for insert
to anon
with check (
  bucket_id = 'cv-pdfs'
  and (storage.foldername(name))[1] = 'anonymous'
  and lower(storage.extension(name)) = 'pdf'
);
