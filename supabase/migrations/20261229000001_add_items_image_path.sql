-- Migration: Add image_path column to items table
-- Purpose: Store Supabase Storage object paths for item photos
-- Date: 2026-12-29
-- Phase: Item Photo Integration (Phase 1)
--
-- IMPORTANT: This migration has NOT been applied yet.
-- The developer must apply it manually using:
--   supabase db push
-- or by pasting this SQL into the Supabase SQL Editor.

-- Add image_path column to items table
-- This column stores the Storage object path only (not signed URLs).
-- Format: business_id/item_id/photo_<unique-id>.jpg
-- Null if no photo uploaded. Signed URLs are generated on-demand.
ALTER TABLE public.items ADD COLUMN image_path text;

-- Add comment for documentation
COMMENT ON COLUMN public.items.image_path IS 'Supabase Storage object path for item photo. Format: business_id/item_id/photo_<uuid>.jpg. Signed URLs generated on-demand, never stored.';
