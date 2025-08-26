-- Migration: Fix anime_episodes.id default to gen_random_uuid() for client-side inserts
ALTER TABLE public.anime_episodes ALTER COLUMN id SET DEFAULT gen_random_uuid();
