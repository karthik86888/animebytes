-- Migration: Create anime_episodes table for episode tracking
CREATE TABLE public.anime_episodes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    anime_title TEXT NOT NULL,
    episode_number INTEGER NOT NULL,
    air_date TIMESTAMPTZ NOT NULL,
    is_watched BOOLEAN DEFAULT false,
    user_id UUID REFERENCES public.user_profiles(id) ON DELETE SET NULL,
    reminder_set BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for performance
CREATE INDEX idx_anime_episodes_user_id ON public.anime_episodes(user_id);
CREATE INDEX idx_anime_episodes_air_date ON public.anime_episodes(air_date);

-- Enable Row Level Security
ALTER TABLE public.anime_episodes ENABLE ROW LEVEL SECURITY;

-- Policy: Users can see and manage their own episodes
CREATE POLICY "users_manage_own_episodes"
ON public.anime_episodes
FOR ALL
TO authenticated
USING (user_id = auth.uid())
WITH CHECK (user_id = auth.uid());

-- Policy: Allow public read (optional, remove if not needed)
CREATE POLICY "public_can_read_episodes"
ON public.anime_episodes
FOR SELECT
TO public
USING (true);
