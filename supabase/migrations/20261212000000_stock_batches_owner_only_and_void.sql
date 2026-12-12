-- Stock batches: Owner-only entry, voiding of untouched batches, ledger guard.

-- Apply once by hand in the Supabase SQL Editor (the baseline already ran there).

alter table public.stock_batches
  add column if not exists is_voided boolean not null default false,
  add column if not exists voided_at timestamptz,
  add column if not exists voided_by uuid references public.profiles(id);

alter table public.stock_batches
  drop constraint if exists stock_batches_remaining_le_received;

alter table public.stock_batches
  add constraint stock_batches_remaining_le_received
  check (quantity_remaining <= quantity_received);

-- Only the Owner creates batches (Staff must never handle purchase cost).

drop policy if exists "owner or staff insert stock batches" on public.stock_batches;

drop policy if exists "owner inserts stock batches" on public.stock_batches;

create policy "owner inserts stock batches" on public.stock_batches
  for insert
  with check (
    business_id = public.auth_business_id()
    and public.auth_role() = 'owner'
    and created_by = auth.uid()
    and quantity_remaining = quantity_received
    and is_voided = false
    and exists (
      select 1 from public.items i
      where i.id = stock_batches.item_id
        and i.business_id = public.auth_business_id()
    )
  );

drop policy if exists "owner updates stock batches" on public.stock_batches;

create policy "owner updates stock batches" on public.stock_batches
  for update
  using (business_id = public.auth_business_id() and public.auth_role() = 'owner')
  with check (business_id = public.auth_business_id() and public.auth_role() = 'owner');

-- Ledger guard: identity, quantities received, cost and date never change; a
-- batch can only be voided while untouched; remaining can only decrease.
-- (A future returns feature must relax the "only decrease" rule by migration.)

create or replace function public.guard_stock_batch_update()
returns trigger
language plpgsql
as $$
begin
  if new.business_id is distinct from old.business_id
     or new.item_id is distinct from old.item_id
     or new.quantity_received is distinct from old.quantity_received
     or new.purchase_cost_per_unit is distinct from old.purchase_cost_per_unit
     or new.received_at is distinct from old.received_at
     or new.created_by is distinct from old.created_by then
    raise exception 'Stock batch ledger fields are immutable';
  end if;

  if old.is_voided and not new.is_voided then
    raise exception 'A voided stock batch cannot be restored';
  end if;

  if old.is_voided and new.quantity_remaining is distinct from old.quantity_remaining then
    raise exception 'A voided stock batch cannot change quantity';
  end if;

  if new.is_voided and not old.is_voided then
    if old.quantity_remaining is distinct from old.quantity_received
       or new.quantity_remaining is distinct from old.quantity_remaining then
      raise exception 'Only an untouched stock batch can be voided';
    end if;
    new.voided_at := coalesce(new.voided_at, now());
    new.voided_by := coalesce(auth.uid(), new.voided_by);
  end if;

  if new.quantity_remaining > old.quantity_remaining then
    raise exception 'Remaining quantity of a stock batch can only decrease';
  end if;

  return new;
end;
$$;

drop trigger if exists trg_guard_stock_batch_update on public.stock_batches;

create trigger trg_guard_stock_batch_update
  before update on public.stock_batches
  for each row execute function public.guard_stock_batch_update();

-- Staff see quantities only: no cost, no voided batches, own business only.

create or replace view public.stock_batches_staff_view
  with (security_barrier = true) as
  select id, business_id, item_id, quantity_received, quantity_remaining,
         received_at, created_by
  from public.stock_batches
  where business_id = public.auth_business_id()
    and not is_voided;

revoke all on public.stock_batches_staff_view from anon;

grant select on public.stock_batches_staff_view to authenticated;

create index if not exists idx_stock_batches_item_open
  on public.stock_batches (item_id, received_at)
  where not is_voided and quantity_remaining > 0;
