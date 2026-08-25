-- ============================================================
-- ElitesCircle Migration: Fix OAuth & Role Trigger
--
-- 1. Updates handle_new_user() trigger to respect role_primary
--    from signup metadata (email signups pass it; Google users
--    don't, so they keep the 'student' default).
-- 2. Adds read_role RPC so the Flutter app can fetch the active
--    role from the profiles table instead of relying on stale
--    user metadata.
-- ============================================================

-- ── 1. Update trigger to honour role_primary from metadata ───────
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  v_role public.user_role;
BEGIN
  -- Use the role from signup metadata if present, otherwise default to student.
  -- Email signups include role_primary in raw_user_meta_data; Google OAuth
  -- signups do not, so they correctly default to student.
  v_role := COALESCE(
    (NEW.raw_user_meta_data->>'role_primary')::public.user_role,
    'student'::public.user_role
  );

  -- Insert base profile
  INSERT INTO public.profiles (id, email, full_name, avatar_url, roles, active_role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'display_name', NEW.raw_user_meta_data->>'full_name', ''),
    NEW.raw_user_meta_data->>'avatar_url',
    ARRAY[v_role],
    v_role
  )
  ON CONFLICT (id) DO NOTHING;

  -- Insert default student profile
  INSERT INTO public.student_profiles (id)
  VALUES (NEW.id)
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

-- ── 2. RPC: Read current active role from profiles table ────────
-- This lets the Flutter app fetch the authoritative role (which may
-- have been updated by admin approval via review_mentor_application)
-- instead of relying on the user_metadata snapshot from signup.
CREATE OR REPLACE FUNCTION public.read_active_role()
RETURNS TABLE(active_role public.user_role, has_mentor_profile BOOLEAN)
LANGUAGE plpgsql
SECURITY DEFINER
STABLE
AS $$
DECLARE
  v_user_id UUID := auth.uid();
  v_role public.user_role;
  v_has_mp BOOLEAN;
BEGIN
  SELECT active_role INTO v_role
  FROM public.profiles
  WHERE id = v_user_id;

  SELECT EXISTS(
    SELECT 1 FROM public.mentor_profiles WHERE id = v_user_id
  ) INTO v_has_mp;

  active_role := v_role;
  has_mentor_profile := v_has_mp;
  RETURN NEXT;
END;
$$;
