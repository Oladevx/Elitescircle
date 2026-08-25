-- ============================================================
-- KingdomMentor Migration 00058: AI Prayer Points RPC
-- Curated scripture concordance + generate_prayer_points(topic)
-- Backs the app's "Scripture Concordance" feature without an
-- external AI provider. Tracks daily usage per user tier.
-- ============================================================

-- 1. Curated concordance table
CREATE TABLE IF NOT EXISTS scripture_concordance (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  keywords TEXT[] NOT NULL,
  theme TEXT NOT NULL,
  reference TEXT NOT NULL,
  verse_text TEXT NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_concordance_theme ON scripture_concordance(theme);

ALTER TABLE scripture_concordance ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "scripture_concordance: public select" ON scripture_concordance;
CREATE POLICY "scripture_concordance: public select"
  ON scripture_concordance FOR SELECT USING (true);

INSERT INTO scripture_concordance (keywords, theme, reference, verse_text) VALUES
  (ARRAY['faith','believe','trust'],'faith','Hebrews 11:1','Now faith is confidence in what we hope for and assurance about what we do not see.'),
  (ARRAY['faith','doubt'],'faith','Mark 9:24','Immediately the boy''s father exclaimed: "I do believe; help me overcome my unbelief!"'),
  (ARRAY['stewardship','money','giving','finance','business'],'stewardship','Luke 16:10','Whoever can be trusted with very little can also be trusted with much, and whoever is dishonest with very little will also be dishonest with much.'),
  (ARRAY['stewardship','work','diligence','career'],'stewardship','Colossians 3:23','Whatever you do, work at it with all your heart, as working for the Lord, not for human masters.'),
  (ARRAY['perseverance','patience','endurance','hardship','difficult','trial'],'perseverance','James 1:2-4','Consider it pure joy, my brothers and sisters, whenever you face trials of many kinds, because you know that the testing of your faith produces perseverance.'),
  (ARRAY['fear','anxiety','worry','afraid','peace'],'peace','Philippians 4:6-7','Do not be anxious about anything, but in every situation, by prayer and petition, with thanksgiving, present your requests to God.'),
  (ARRAY['wisdom','guidance','decision','direction','leadership'],'wisdom','James 1:5','If any of you lacks wisdom, you should ask God, who gives generously to all without finding fault, and it will be given to you.'),
  (ARRAY['forgiveness','forgive','bitterness','offense'],'forgiveness','Ephesians 4:32','Be kind and compassionate to one another, forgiving each other, just as in Christ God forgave you.'),
  (ARRAY['prayer','intercession','pray'],'prayer','1 Thessalonians 5:16-18','Rejoice always, pray continually, give thanks in all circumstances; for this is God''s will for you in Christ Jesus.'),
  (ARRAY['provision','need','poverty','supply'],'provision','Philippians 4:19','And my God will meet all your needs according to the riches of his glory in Christ Jesus.'),
  (ARRAY['love','relationship','marriage','family'],'love','1 Corinthians 13:4-5','Love is patient, love is kind. It does not envy, it does not boast, it is not proud.'),
  (ARRAY['purpose','calling','destiny','vision'],'purpose','Jeremiah 29:11','"For I know the plans I have for you," declares the LORD, "plans to prosper you and not to harm you, plans to give you hope and a future."'),
  (ARRAY['healing','sick','health','recovery'],'healing','Psalm 103:2-3','Praise the LORD, my soul, and forget not all his benefits— who forgives all your sins and heals all your diseases.'),
  (ARRAY['mentorship','disciple','teach','mentor'],'discipleship','2 Timothy 2:2','And the things you have heard me say in the presence of many witnesses entrust to reliable people who will also be qualified to teach others.');

-- 2. Prayer point generation RPC (SECURITY DEFINER so usage tracking works under RLS)
CREATE OR REPLACE FUNCTION generate_prayer_points(p_topic TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_topic_lower TEXT := lower(coalesce(p_topic, ''));
  v_topic_trimmed TEXT := trim(coalesce(p_topic, ''));
  v_count INT := 0;
  v_scriptures JSONB;
  v_points JSONB;
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'NOT_AUTHENTICATED';
  END IF;

  IF length(v_topic_trimmed) < 3 THEN
    RAISE EXCEPTION 'TOPIC_TOO_SHORT';
  END IF;

  -- Daily usage limit enforcement (starter tier default: 10/day)
  INSERT INTO user_ai_usage_limits (user_id)
  VALUES (v_user_id)
  ON CONFLICT (user_id) DO NOTHING;

  UPDATE user_ai_usage_limits
  SET daily_usage_count = CASE WHEN last_reset_date < CURRENT_DATE THEN 1 ELSE daily_usage_count + 1 END,
      last_reset_date = CURRENT_DATE,
      updated_at = NOW()
  WHERE user_id = v_user_id
  RETURNING daily_usage_count INTO v_count;

  IF v_count > 10 THEN
    RAISE EXCEPTION 'DAILY_LIMIT_REACHED';
  END IF;

  WITH matches AS (
    SELECT DISTINCT theme, reference, verse_text
    FROM scripture_concordance
    WHERE EXISTS (
      SELECT 1 FROM unnest(keywords) AS kw
      WHERE v_topic_lower LIKE '%' || kw || '%'
    )
    ORDER BY theme, reference
    LIMIT 3
  ),
  resolved AS (
    SELECT * FROM matches
    UNION ALL
    SELECT theme, reference, verse_text
    FROM (
      SELECT theme, reference, verse_text,
             ROW_NUMBER() OVER (ORDER BY ARRAY_POSITION(ARRAY['faith','peace','wisdom'], theme)) AS rn
      FROM scripture_concordance
      WHERE theme IN ('faith', 'peace', 'wisdom')
    ) fallback_rows
    WHERE rn <= 3 AND NOT EXISTS (SELECT 1 FROM matches)
  )
  SELECT
    jsonb_agg(jsonb_build_object('reference', r.reference, 'text', r.verse_text)),
    jsonb_agg(
      jsonb_build_array(
        CASE
          WHEN EXISTS (SELECT 1 FROM matches m WHERE m.reference = r.reference) THEN
            'Thank God for His Word on ' || r.theme || ' as revealed in ' || r.reference ||
              '; pray it boldly over "' || v_topic_trimmed || '".'
          ELSE
            'Commit "' || v_topic_trimmed || '" to God in prayer, anchored on ' || r.reference || '.'
        END,
        'Ask the Holy Spirit for wisdom and obedient next steps regarding "' || v_topic_trimmed || '".',
        'Declare God''s peace and faithfulness over every unknown in "' || v_topic_trimmed || '", trusting His perfect timing.'
      )
    )
  INTO v_scriptures, v_points
  FROM resolved r;

  RETURN jsonb_build_object(
    'topic', v_topic_trimmed,
    'suggestedScriptures', COALESCE(v_scriptures, '[]'::jsonb),
    'prayerPoints', COALESCE(v_points, '[]'::jsonb),
    'userTier', COALESCE((SELECT tier FROM user_ai_usage_limits WHERE user_id = v_user_id), 'starter'),
    'remainingDailyCalls', GREATEST(10 - v_count, 0)
  );
END;
$$;
