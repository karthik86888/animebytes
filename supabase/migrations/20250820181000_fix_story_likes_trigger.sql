-- Fix and re-create the trigger and function for updating like_count in anime_stories

DROP TRIGGER IF EXISTS update_story_like_count_trigger ON public.story_likes;
DROP FUNCTION IF EXISTS public.update_story_like_count;

CREATE OR REPLACE FUNCTION public.update_story_like_count()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE public.anime_stories
        SET like_count = like_count + 1
        WHERE id = NEW.story_id;
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE public.anime_stories
        SET like_count = GREATEST(like_count - 1, 0)
        WHERE id = OLD.story_id;
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER update_story_like_count_trigger
    AFTER INSERT OR DELETE ON public.story_likes
    FOR EACH ROW EXECUTE FUNCTION public.update_story_like_count();
