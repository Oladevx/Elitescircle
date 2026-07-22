-- ====================================================================
-- KINGDOMMENTOR - PHASE 4: COMMUNITY & REALTIME MIGRATION SQL
-- ====================================================================

-- 1. CUSTOM ENUMS
CREATE TYPE public.post_type AS ENUM ('discussion', 'prayer_request', 'testimony', 'announcement', 'file_share');
CREATE TYPE public.report_status AS ENUM ('pending', 'resolved', 'dismissed');

-- 2. TABLES

-- Community Posts Table
CREATE TABLE IF NOT EXISTS public.community_posts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NOT NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  post_type public.post_type NOT NULL DEFAULT 'discussion',
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  file_url TEXT NULL,
  is_pinned BOOLEAN NOT NULL DEFAULT FALSE,
  likes_count INTEGER NOT NULL DEFAULT 0,
  comments_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Community Comments Table
CREATE TABLE IF NOT EXISTS public.community_comments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id UUID NOT NULL REFERENCES public.community_posts(id) ON DELETE CASCADE,
  author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  content TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Community Content Reports Table
CREATE TABLE IF NOT EXISTS public.community_post_reports (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  post_id UUID REFERENCES public.community_posts(id) ON DELETE SET NULL,
  comment_id UUID REFERENCES public.community_comments(id) ON DELETE SET NULL,
  reporter_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  reason TEXT NOT NULL,
  status public.report_status NOT NULL DEFAULT 'pending',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT unique_reporter_post UNIQUE (post_id, reporter_id)
);

-- 3. TRIGGER FOR AUTOMATED COMMENT COUNT
CREATE OR REPLACE FUNCTION public.update_post_comment_count()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    UPDATE public.community_posts
    SET comments_count = comments_count + 1, updated_at = NOW()
    WHERE id = NEW.post_id;
  ELSIF TG_OP = 'DELETE' THEN
    UPDATE public.community_posts
    SET comments_count = GREATEST(0, comments_count - 1), updated_at = NOW()
    WHERE id = OLD.post_id;
  END IF;
  RETURN NULL;
END;
$$;

DROP TRIGGER IF EXISTS on_community_comment_change ON public.community_comments;
CREATE TRIGGER on_community_comment_change
  AFTER INSERT OR DELETE ON public.community_comments
  FOR EACH ROW EXECUTE FUNCTION public.update_post_comment_count();

-- 4. ROW LEVEL SECURITY (RLS) POLICIES

ALTER TABLE public.community_posts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.community_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.community_post_reports ENABLE ROW LEVEL SECURITY;

-- Posts Policies
CREATE POLICY "Enrolled students and mentors can view community posts"
  ON public.community_posts FOR SELECT
  USING (
    EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR
    public.is_enrolled(auth.uid(), program_id) OR
    public.is_admin(auth.uid())
  );

CREATE POLICY "Enrolled students and mentors can create posts"
  ON public.community_posts FOR INSERT
  WITH CHECK (
    auth.uid() = author_id AND
    (
      EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR
      public.is_enrolled(auth.uid(), program_id)
    ) AND
    (post_type != 'announcement' OR EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()))
  );

CREATE POLICY "Authors and mentors can delete posts"
  ON public.community_posts FOR DELETE
  USING (
    auth.uid() = author_id OR
    EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = program_id AND mentor_id = auth.uid()) OR
    public.is_admin(auth.uid())
  );

-- Comments Policies
CREATE POLICY "Enrolled students and mentors can view comments"
  ON public.community_comments FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.community_posts cp 
      WHERE cp.id = post_id AND (
        EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = cp.program_id AND mentor_id = auth.uid()) OR
        public.is_enrolled(auth.uid(), cp.program_id) OR
        public.is_admin(auth.uid())
      )
    )
  );

CREATE POLICY "Enrolled students and mentors can insert comments"
  ON public.community_comments FOR INSERT
  WITH CHECK (
    auth.uid() = author_id AND
    EXISTS (
      SELECT 1 FROM public.community_posts cp 
      WHERE cp.id = post_id AND (
        EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = cp.program_id AND mentor_id = auth.uid()) OR
        public.is_enrolled(auth.uid(), cp.program_id)
      )
    )
  );

CREATE POLICY "Authors and mentors can delete comments"
  ON public.community_comments FOR DELETE
  USING (
    auth.uid() = author_id OR
    EXISTS (
      SELECT 1 FROM public.community_posts cp 
      JOIN public.mentorship_programs mp ON mp.id = cp.program_id
      WHERE cp.id = post_id AND mp.mentor_id = auth.uid()
    ) OR
    public.is_admin(auth.uid())
  );

-- Reports Policies
CREATE POLICY "Users can create content reports"
  ON public.community_post_reports FOR INSERT
  WITH CHECK (auth.uid() = reporter_id);

CREATE POLICY "Admins can view content reports"
  ON public.community_post_reports FOR SELECT
  USING (public.is_admin(auth.uid()));

-- 5. RPC FUNCTIONS

-- RPC: Pin/Unpin Community Post (Max 3 pinned posts)
CREATE OR REPLACE FUNCTION public.pin_community_post(p_post_id UUID, p_pinned BOOLEAN)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_mentor_id UUID := auth.uid();
  v_program_id UUID;
  v_pinned_count INTEGER;
BEGIN
  SELECT program_id INTO v_program_id FROM public.community_posts WHERE id = p_post_id;

  IF NOT EXISTS (SELECT 1 FROM public.mentorship_programs WHERE id = v_program_id AND mentor_id = v_mentor_id) 
     AND NOT public.is_admin(v_mentor_id) THEN
    RAISE EXCEPTION 'Only the program mentor can pin posts';
  END IF;

  IF p_pinned THEN
    SELECT COUNT(*) INTO v_pinned_count FROM public.community_posts WHERE program_id = v_program_id AND is_pinned = true;
    IF v_pinned_count >= 3 THEN
      -- Unpin oldest
      UPDATE public.community_posts 
      SET is_pinned = false 
      WHERE id = (
        SELECT id FROM public.community_posts 
        WHERE program_id = v_program_id AND is_pinned = true 
        ORDER BY created_at ASC LIMIT 1
      );
    END IF;
  END IF;

  UPDATE public.community_posts SET is_pinned = p_pinned, updated_at = NOW() WHERE id = p_post_id;
END;
$$;

-- 6. INDEXES
CREATE INDEX IF NOT EXISTS idx_posts_program ON public.community_posts (program_id);
CREATE INDEX IF NOT EXISTS idx_posts_pinned ON public.community_posts (program_id, is_pinned);
CREATE INDEX IF NOT EXISTS idx_comments_post ON public.community_comments (post_id);
