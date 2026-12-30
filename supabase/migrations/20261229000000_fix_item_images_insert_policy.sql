-- Fix item-images INSERT policy: qualify ambiguous column references.
--
-- ROOT CAUSE: The original policy used unqualified "name" inside a correlated
-- EXISTS subquery. PostgreSQL resolved it to items.name (item display name)
-- instead of storage.objects.name (object path), causing all uploads to fail
-- with 403.
--
-- CORRECTION: Explicitly qualify both folder extraction calls with
-- storage.objects.name to reference the outer object path, not the item name.
--
-- Apply once via Supabase SQL Editor after verifying the corrected logic.

drop policy if exists "item images: owner uploads own business" on storage.objects;

create policy "item images: owner uploads own business"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'item-images'
    and public.auth_role() = 'owner'
    and (storage.foldername(storage.objects.name))[1] = public.auth_business_id()::text
    and exists (
      select 1 from public.items i
      where i.id::text = (storage.foldername(storage.objects.name))[2]
        and i.business_id = public.auth_business_id()
    )
  );
