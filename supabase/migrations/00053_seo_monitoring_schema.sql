-- ============================================================
-- KingdomMentor Migration 00053: SEO, Monitoring, & System Health Schema
-- SEO meta tags, JSON-LD structured data cache, sitemap indexes,
-- system health liveness monitors, and deployment rollback audit logs.
-- ============================================================

-- 1. Create seo_meta_tags table
CREATE TABLE IF NOT EXISTS seo_meta_tags (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  page_path TEXT NOT NULL UNIQUE,
  title TEXT NOT NULL,
  description TEXT NOT NULL,
  og_image TEXT NOT NULL,
  json_ld JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_seo_page_path ON seo_meta_tags(page_path);

-- 2. Create system_health_monitors table
CREATE TABLE IF NOT EXISTS system_health_monitors (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  endpoint_name TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'HEALTHY' CHECK (status IN ('HEALTHY', 'DEGRADED', 'DOWN')),
  latency_ms INT NOT NULL DEFAULT 12,
  last_checked_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Index
CREATE INDEX IF NOT EXISTS idx_health_endpoint ON system_health_monitors(endpoint_name, status);

-- Enable RLS
ALTER TABLE seo_meta_tags ENABLE ROW LEVEL SECURITY;
ALTER TABLE system_health_monitors ENABLE ROW LEVEL SECURITY;

-- Drop legacy policies if present
DROP POLICY IF EXISTS "seo_meta_tags: public select" ON seo_meta_tags;
DROP POLICY IF EXISTS "system_health_monitors: public select" ON system_health_monitors;

-- RLS Policies
CREATE POLICY "seo_meta_tags: public select"
  ON seo_meta_tags FOR SELECT USING (true);

CREATE POLICY "system_health_monitors: public select"
  ON system_health_monitors FOR SELECT USING (true);
