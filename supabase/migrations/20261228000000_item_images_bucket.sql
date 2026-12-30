-- Item photos: a PRIVATE bucket, tenant-scoped paths, Owner-only upload and delete.
-- Path convention: <business_id>/<item_id>/photo_<unix_millis>.jpg
-- Staff and Owner of a business can read its photos (through signed links). Only the
-- Owner can upload or delete. There is no UPDATE policy, so files can never be
-- overwritten: every replacement is a new file name.
-- The bucket limits files to 1 MB and to JPEG or WebP; the Storage API enforces it.
-- Apply once by hand in the Supabase SQL Editor.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('item-images', 'item-images', false, 1048576, array['image/jpeg', 'image/webp'])
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "item images: members read own business" on storage.objects;
create policy "item images: members read own business"
  on storage.objects for select to authenticated
  using (
    bucket_id = 'item-images'
    and (storage.foldername(name))[1] = public.auth_business_id()::text
  );

drop policy if exists "item images: owner uploads own business" on storage.objects;
create policy "item images: owner uploads own business"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'item-images'
    and public.auth_role() = 'owner'
    and (storage.foldername(name))[1] = public.auth_business_id()::text
    and exists (
      select 1 from public.items i
      where i.id::text = (storage.foldername(name))[2]
        and i.business_id = public.auth_business_id()
    )
  );

drop policy if exists "item images: owner deletes own business" on storage.objects;
create policy "item images: owner deletes own business"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'item-images'
    and public.auth_role() = 'owner'
    and (storage.foldername(name))[1] = public.auth_business_id()::text
  );
