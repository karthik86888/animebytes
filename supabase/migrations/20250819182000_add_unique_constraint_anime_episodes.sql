-- Migration: Add unique constraint for upsert on anime_episodes
ALTER TABLE public.anime_episodes
ADD CONSTRAINT unique_anime_episode UNIQUE (anime_title, episode_number, air_date);
