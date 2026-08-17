insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'exercise-media',
  'exercise-media',
  true,
  10485760,
  array['image/gif']::text[]
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists exercise_media_objects_select on storage.objects;

create policy exercise_media_objects_select
on storage.objects for select
to anon, authenticated
using (bucket_id = 'exercise-media');

do $$
declare
  matched_exercises integer;
begin
  select count(*)
  into matched_exercises
  from public.exercises
  where slug in (
    'bench-press', 'barbell-squat', 'lat-pulldown', 'leg-press',
    'conventional-deadlift', 'dumbbell-curl', 'triceps-pushdown',
    'dumbbell-shoulder-press', 'lateral-raise', 'seated-cable-row',
    'face-pull', 'machine-chest-press', 'pull-up',
    'incline-dumbbell-press', 'seated-leg-curl', 'leg-extension'
  );

  if matched_exercises <> 16 then
    raise exception 'Expected 16 exercise slugs, found %', matched_exercises;
  end if;
end;
$$;

with media(slug, storage_path) as (
  values
    ('bench-press', 'exercises/bench-press/exercise.gif'),
    ('barbell-squat', 'exercises/barbell-squat/exercise.gif'),
    ('lat-pulldown', 'exercises/lat-pulldown/exercise.gif'),
    ('leg-press', 'exercises/leg-press/exercise.gif'),
    ('conventional-deadlift', 'exercises/conventional-deadlift/exercise.gif'),
    ('dumbbell-curl', 'exercises/dumbbell-curl/exercise.gif'),
    ('triceps-pushdown', 'exercises/triceps-pushdown/exercise.gif'),
    ('dumbbell-shoulder-press', 'exercises/dumbbell-shoulder-press/exercise.gif'),
    ('lateral-raise', 'exercises/lateral-raise/exercise.gif'),
    ('seated-cable-row', 'exercises/seated-cable-row/exercise.gif'),
    ('face-pull', 'exercises/face-pull/exercise.gif'),
    ('machine-chest-press', 'exercises/machine-chest-press/exercise.gif'),
    ('pull-up', 'exercises/pull-up/exercise.gif'),
    ('incline-dumbbell-press', 'exercises/incline-dumbbell-press/exercise.gif'),
    ('seated-leg-curl', 'exercises/seated-leg-curl/exercise.gif'),
    ('leg-extension', 'exercises/leg-extension/exercise.gif')
)
insert into public.exercise_media (
  exercise_id, media_type, storage_path, thumbnail_path, sort_order, is_active
)
select exercise.id, 'gif', media.storage_path, null, 0, true
from media
join public.exercises exercise on exercise.slug = media.slug
on conflict (exercise_id, media_type, storage_path) do update
set
  thumbnail_path = excluded.thumbnail_path,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active;

do $$
declare
  active_media_count integer;
begin
  select count(*)
  into active_media_count
  from public.exercise_media media
  join public.exercises exercise on exercise.id = media.exercise_id
  where exercise.slug in (
    'bench-press', 'barbell-squat', 'lat-pulldown', 'leg-press',
    'conventional-deadlift', 'dumbbell-curl', 'triceps-pushdown',
    'dumbbell-shoulder-press', 'lateral-raise', 'seated-cable-row',
    'face-pull', 'machine-chest-press', 'pull-up',
    'incline-dumbbell-press', 'seated-leg-curl', 'leg-extension'
  )
    and media.media_type = 'gif'
    and media.is_active;

  if active_media_count <> 16 then
    raise exception 'Expected 16 active GIF records, found %', active_media_count;
  end if;
end;
$$;
