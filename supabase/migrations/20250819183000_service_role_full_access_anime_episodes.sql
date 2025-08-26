-- Migration: Allow service_role full access to anime_episodes for backend sync
CREATE POLICY "service_role_full_access"
ON public.anime_episodes
FOR ALL
TO service_role
USING (true)
WITH CHECK (true);
