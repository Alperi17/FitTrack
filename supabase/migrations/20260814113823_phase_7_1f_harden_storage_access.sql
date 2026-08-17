-- Public buckets serve object URLs without a storage.objects SELECT policy.
-- Keeping no object mutation policies prevents client uploads and deletes.
drop policy if exists exercise_media_objects_select on storage.objects;
