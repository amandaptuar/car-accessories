-- ============================================================================
-- AutoParts Hub — Supabase Storage Bucket & Policies
-- ============================================================================

INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'autoparts-media',
  'autoparts-media',
  TRUE,
  5242880, -- 5 MB
  ARRAY['image/jpeg', 'image/png', 'image/webp']
)
ON CONFLICT (id) DO NOTHING;

DROP POLICY IF EXISTS "Public read autoparts media" ON storage.objects;
CREATE POLICY "Public read autoparts media"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'autoparts-media');

DROP POLICY IF EXISTS "Admin upload autoparts media" ON storage.objects;
CREATE POLICY "Admin upload autoparts media"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'autoparts-media' AND public.is_admin());

DROP POLICY IF EXISTS "Admin update autoparts media" ON storage.objects;
CREATE POLICY "Admin update autoparts media"
  ON storage.objects FOR UPDATE
  USING (bucket_id = 'autoparts-media' AND public.is_admin());

DROP POLICY IF EXISTS "Admin delete autoparts media" ON storage.objects;
CREATE POLICY "Admin delete autoparts media"
  ON storage.objects FOR DELETE
  USING (bucket_id = 'autoparts-media' AND public.is_admin());
