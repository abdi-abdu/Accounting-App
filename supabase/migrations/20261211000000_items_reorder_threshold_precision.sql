-- Migration: widen items.reorder_threshold to numeric(14,3).
-- Quantities are stored locally as whole thousandths (2.5 kg = 2500 milli-units)
-- and sent to Supabase as 3-decimal strings, so the column needs 3 decimals.
-- Existing values are preserved; this only widens the precision.
-- Apply to the live project by hand in the SQL Editor.

alter table public.items alter column reorder_threshold type numeric(14,3);
alter table public.items alter column reorder_threshold set default 0;
