-- ====================================================================
-- KINGDOMMENTOR - PHASE 13: AI FEATURES MIGRATION SQL
-- ====================================================================

-- 1. EXTENSION
CREATE EXTENSION IF NOT EXISTS vector;

-- 2. TABLES

-- Sermon Transcripts & Vector Embeddings Table
CREATE TABLE IF NOT EXISTS public.sermon_transcripts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  program_id UUID NULL REFERENCES public.mentorship_programs(id) ON DELETE CASCADE,
  lesson_id UUID NULL REFERENCES public.curriculum_lessons(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  transcript_text TEXT NOT NULL,
  embedding vector(1536) NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- AI Conversation Threads Table
CREATE TABLE IF NOT EXISTS public.ai_conversation_threads (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  feature_context TEXT NOT NULL DEFAULT 'disciple_assistant',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- AI Conversation Messages Table
CREATE TABLE IF NOT EXISTS public.ai_conversation_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  thread_id UUID NOT NULL REFERENCES public.ai_conversation_threads(id) ON DELETE CASCADE,
  sender_role TEXT NOT NULL CHECK (sender_role IN ('user', 'assistant')),
  content TEXT NOT NULL,
  scripture_citations JSONB NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. RLS POLICIES

ALTER TABLE public.sermon_transcripts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_conversation_threads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ai_conversation_messages ENABLE ROW LEVEL SECURITY;

-- Transcripts Policies
CREATE POLICY "Public can view published sermon transcripts"
  ON public.sermon_transcripts FOR SELECT
  USING (true);

-- Threads & Messages Policies
CREATE POLICY "Users can manage their AI conversation threads"
  ON public.ai_conversation_threads FOR ALL
  USING (auth.uid() = user_id OR public.is_admin(auth.uid()));

CREATE POLICY "Users can manage their AI messages"
  ON public.ai_conversation_messages FOR ALL
  USING (
    EXISTS (SELECT 1 FROM public.ai_conversation_threads WHERE id = thread_id AND user_id = auth.uid()) OR
    public.is_admin(auth.uid())
  );

-- 4. SECURITY DEFINER RPC: pgvector Cosine Similarity Match Engine
CREATE OR REPLACE FUNCTION public.match_sermon_transcripts(
  query_embedding vector(1536),
  match_threshold FLOAT DEFAULT 0.5,
  match_count INT DEFAULT 5
)
RETURNS TABLE (
  id UUID,
  program_id UUID,
  title TEXT,
  transcript_text TEXT,
  similarity FLOAT
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY
  SELECT
    st.id,
    st.program_id,
    st.title,
    st.transcript_text,
    1 - (st.embedding <=> query_embedding) AS similarity
  FROM public.sermon_transcripts st
  WHERE st.embedding IS NOT NULL
    AND 1 - (st.embedding <=> query_embedding) > match_threshold
  ORDER BY st.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;

-- 5. INDEXES
CREATE INDEX IF NOT EXISTS idx_transcripts_program ON public.sermon_transcripts (program_id);
CREATE INDEX IF NOT EXISTS idx_ai_messages_thread ON public.ai_conversation_messages (thread_id);
