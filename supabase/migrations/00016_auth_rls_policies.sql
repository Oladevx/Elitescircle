-- ============================================================
-- KingdomMentor Migration 00016: Auth & Profiles RLS Policies
-- First line of defense RLS policies for users and profiles tables.
-- ============================================================

-- users table policies
CREATE POLICY "users: self read"
  ON users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "users: admin full access"
  ON users FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users u
      WHERE u.id = auth.uid() AND u.role_primary = 'admin'
    )
  );

-- profiles table policies
CREATE POLICY "profiles: self read"
  ON profiles FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "profiles: self update"
  ON profiles FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "profiles: self insert"
  ON profiles FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "profiles: admin full access"
  ON profiles FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM users u
      WHERE u.id = auth.uid() AND u.role_primary = 'admin'
    )
  );
