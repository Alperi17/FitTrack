begin;

create temporary table exercise_taxonomy_backfill (
  slug text primary key,
  primary_muscle_group text not null,
  secondary_muscle_groups text[] not null
) on commit drop;

insert into exercise_taxonomy_backfill (
  slug,
  primary_muscle_group,
  secondary_muscle_groups
)
values
  ('ab-wheel-rollout', 'Karın', array['Omuz', 'Sırt']),
  ('air-bike', 'Full Body', array['Quadriceps', 'Sırt', 'Omuz']),
  ('ankle-dorsiflexion-mobilization', 'Baldır', array['Quadriceps']),
  ('arnold-press', 'Omuz', array['Triceps']),
  ('assisted-dip', 'Triceps', array['Göğüs', 'Omuz']),
  ('assisted-pull-up', 'Sırt', array['Biceps', 'Ön Kol']),
  ('barbell-curl', 'Biceps', array['Ön Kol']),
  ('barbell-row', 'Sırt', array['Biceps', 'Ön Kol', 'Omuz']),
  ('barbell-squat', 'Quadriceps', array['Glute', 'Karın']),
  ('battle-rope-waves', 'Omuz', array['Karın', 'Sırt']),
  ('bench-dip', 'Triceps', array['Göğüs', 'Omuz']),
  ('bench-press', 'Göğüs', array['Triceps', 'Omuz']),
  ('bicycle-crunch', 'Karın', array[]::text[]),
  ('bird-dog', 'Karın', array['Glute', 'Bel']),
  ('bodyweight-squat', 'Quadriceps', array['Glute', 'Karın']),
  ('bulgarian-split-squat', 'Quadriceps', array['Glute', 'Karın']),
  ('burpee', 'Full Body', array['Göğüs', 'Quadriceps', 'Karın']),
  ('cable-crossover', 'Göğüs', array['Omuz']),
  ('cable-crunch', 'Karın', array[]::text[]),
  ('cable-curl', 'Biceps', array['Ön Kol']),
  ('cable-glute-kickback', 'Glute', array['Hamstring']),
  ('cable-lateral-raise', 'Omuz', array[]::text[]),
  ('cable-rear-delt-fly', 'Omuz', array['Sırt']),
  ('cable-upright-row', 'Omuz', array['Sırt']),
  ('cat-cow', 'Bel', array['Sırt', 'Karın']),
  ('chest-supported-row', 'Sırt', array['Omuz', 'Biceps', 'Ön Kol']),
  ('close-grip-bench-press', 'Triceps', array['Göğüs', 'Omuz']),
  ('concentration-curl', 'Biceps', array['Ön Kol']),
  ('conventional-deadlift', 'Hamstring', array['Glute', 'Bel', 'Sırt', 'Ön Kol']),
  ('crunch', 'Karın', array[]::text[]),
  ('dead-bug', 'Karın', array['Kalça']),
  ('decline-bench-press', 'Göğüs', array['Triceps', 'Omuz']),
  ('diamond-push-up', 'Triceps', array['Göğüs', 'Omuz', 'Karın']),
  ('dumbbell-curl', 'Biceps', array['Ön Kol']),
  ('dumbbell-fly', 'Göğüs', array['Omuz']),
  ('dumbbell-front-raise', 'Omuz', array[]::text[]),
  ('dumbbell-pullover', 'Sırt', array['Göğüs', 'Triceps']),
  ('dumbbell-shoulder-press', 'Omuz', array['Triceps']),
  ('dumbbell-step-up', 'Quadriceps', array['Glute', 'Karın']),
  ('elliptical', 'Full Body', array['Quadriceps', 'Glute']),
  ('face-pull', 'Omuz', array['Sırt']),
  ('front-squat', 'Quadriceps', array['Glute', 'Karın']),
  ('glute-bridge', 'Glute', array['Hamstring']),
  ('goblet-squat', 'Quadriceps', array['Glute', 'Karın']),
  ('good-morning', 'Hamstring', array['Glute', 'Bel']),
  ('hack-squat', 'Quadriceps', array['Glute']),
  ('hammer-curl', 'Biceps', array['Ön Kol']),
  ('hanging-knee-raise', 'Karın', array['Ön Kol']),
  ('high-knees', 'Quadriceps', array['Karın', 'Baldır']),
  ('hip-flexor-stretch', 'Kalça', array['Quadriceps']),
  ('hip-thrust', 'Glute', array['Hamstring']),
  ('hollow-body-hold', 'Karın', array[]::text[]),
  ('incline-barbell-press', 'Göğüs', array['Omuz', 'Triceps']),
  ('incline-dumbbell-curl', 'Biceps', array['Ön Kol']),
  ('incline-dumbbell-press', 'Göğüs', array['Omuz', 'Triceps']),
  ('inverted-row', 'Sırt', array['Biceps', 'Ön Kol', 'Omuz', 'Karın']),
  ('jump-rope', 'Baldır', array['Omuz', 'Quadriceps']),
  ('jumping-jack', 'Full Body', array['Quadriceps', 'Omuz']),
  ('kettlebell-swing', 'Glute', array['Hamstring', 'Karın']),
  ('lat-pulldown', 'Sırt', array['Biceps', 'Ön Kol']),
  ('lateral-raise', 'Omuz', array[]::text[]),
  ('leg-extension', 'Quadriceps', array[]::text[]),
  ('leg-press', 'Quadriceps', array['Glute']),
  ('lying-leg-curl', 'Hamstring', array['Baldır']),
  ('machine-chest-press', 'Göğüs', array['Triceps', 'Omuz']),
  ('machine-seated-row', 'Sırt', array['Biceps', 'Ön Kol', 'Omuz']),
  ('machine-shoulder-press', 'Omuz', array['Triceps']),
  ('mountain-climber', 'Karın', array['Omuz', 'Quadriceps']),
  ('neutral-grip-pulldown', 'Sırt', array['Biceps', 'Ön Kol']),
  ('nordic-hamstring-curl', 'Hamstring', array['Glute']),
  ('one-arm-dumbbell-row', 'Sırt', array['Biceps', 'Ön Kol']),
  ('overhead-press', 'Omuz', array['Triceps', 'Karın']),
  ('overhead-triceps-extension', 'Triceps', array['Omuz']),
  ('pallof-press', 'Karın', array['Omuz']),
  ('pec-deck-fly', 'Göğüs', array['Omuz']),
  ('plank', 'Karın', array['Omuz']),
  ('preacher-curl', 'Biceps', array['Ön Kol']),
  ('pull-up', 'Sırt', array['Biceps', 'Ön Kol', 'Karın']),
  ('push-up', 'Göğüs', array['Triceps', 'Omuz', 'Karın']),
  ('rear-delt-fly', 'Omuz', array['Sırt']),
  ('reverse-crunch', 'Karın', array[]::text[]),
  ('reverse-curl', 'Biceps', array['Ön Kol']),
  ('reverse-lunge', 'Quadriceps', array['Glute', 'Karın']),
  ('reverse-pec-deck', 'Omuz', array['Sırt']),
  ('romanian-deadlift', 'Hamstring', array['Glute', 'Bel']),
  ('rope-overhead-triceps-extension', 'Triceps', array['Omuz']),
  ('rowing-machine', 'Full Body', array['Sırt', 'Quadriceps', 'Biceps']),
  ('russian-twist', 'Karın', array[]::text[]),
  ('seated-cable-row', 'Sırt', array['Biceps', 'Ön Kol', 'Omuz']),
  ('seated-calf-raise', 'Baldır', array[]::text[]),
  ('seated-leg-curl', 'Hamstring', array['Baldır']),
  ('side-plank', 'Karın', array['Omuz', 'Glute']),
  ('single-arm-triceps-pushdown', 'Triceps', array[]::text[]),
  ('single-leg-calf-raise', 'Baldır', array[]::text[]),
  ('single-leg-romanian-deadlift', 'Hamstring', array['Glute', 'Karın']),
  ('ski-erg', 'Full Body', array['Sırt', 'Triceps', 'Karın']),
  ('skull-crusher', 'Triceps', array[]::text[]),
  ('stair-climber', 'Quadriceps', array['Glute', 'Baldır']),
  ('standing-calf-raise', 'Baldır', array[]::text[]),
  ('stationary-bike', 'Quadriceps', array['Hamstring', 'Glute']),
  ('straight-arm-pulldown', 'Sırt', array['Karın']),
  ('sumo-deadlift', 'Glute', array['Hamstring', 'Quadriceps', 'Bel']),
  ('t-bar-row', 'Sırt', array['Biceps', 'Ön Kol', 'Omuz']),
  ('thoracic-rotation', 'Sırt', array['Karın', 'Omuz']),
  ('treadmill-run', 'Quadriceps', array['Hamstring', 'Glute', 'Baldır']),
  ('treadmill-walk', 'Quadriceps', array['Hamstring', 'Glute', 'Baldır']),
  ('triceps-pushdown', 'Triceps', array[]::text[]),
  ('walking-lunge', 'Quadriceps', array['Glute', 'Karın']),
  ('wide-grip-lat-pulldown', 'Sırt', array['Biceps', 'Ön Kol']),
  ('worlds-greatest-stretch', 'Kalça', array['Hamstring', 'Sırt']);

do $$
declare
  controlled_groups constant text[] := array[
    'Göğüs',
    'Sırt',
    'Omuz',
    'Biceps',
    'Triceps',
    'Ön Kol',
    'Quadriceps',
    'Hamstring',
    'Glute',
    'Baldır',
    'Karın',
    'Kalça',
    'Bel',
    'Full Body'
  ];
begin
  if (select count(*) from exercise_taxonomy_backfill) <> 110 then
    raise exception 'Exercise taxonomy mapping must contain exactly 110 rows.';
  end if;

  if exists (
    select 1
    from exercise_taxonomy_backfill taxonomy
    left join public.exercises exercise on exercise.slug = taxonomy.slug
    where exercise.id is null
  ) then
    raise exception 'Exercise taxonomy mapping contains an unknown slug.';
  end if;

  if exists (
    select 1
    from exercise_taxonomy_backfill taxonomy
    where not taxonomy.primary_muscle_group = any(controlled_groups)
  ) then
    raise exception 'Exercise taxonomy mapping contains an invalid primary muscle group.';
  end if;

  if exists (
    select 1
    from exercise_taxonomy_backfill taxonomy
    cross join lateral unnest(taxonomy.secondary_muscle_groups) muscle_group
    where not muscle_group = any(controlled_groups)
  ) then
    raise exception 'Exercise taxonomy mapping contains an invalid secondary muscle group.';
  end if;

  if exists (
    select 1
    from exercise_taxonomy_backfill taxonomy
    where taxonomy.primary_muscle_group = any(taxonomy.secondary_muscle_groups)
  ) then
    raise exception 'Primary muscle group cannot also be secondary.';
  end if;

  if exists (
    select 1
    from exercise_taxonomy_backfill taxonomy
    where cardinality(taxonomy.secondary_muscle_groups) <> (
      select count(distinct muscle_group)
      from unnest(taxonomy.secondary_muscle_groups) muscle_group
    )
  ) then
    raise exception 'Exercise taxonomy mapping contains duplicate secondary muscle groups.';
  end if;
end
$$;

alter table public.exercises disable trigger set_exercises_updated_at;

update public.exercises exercise
set
  primary_muscle_group = taxonomy.primary_muscle_group,
  secondary_muscle_groups = taxonomy.secondary_muscle_groups
from exercise_taxonomy_backfill taxonomy
where exercise.slug = taxonomy.slug
  and (
    exercise.primary_muscle_group is distinct from taxonomy.primary_muscle_group
    or exercise.secondary_muscle_groups is distinct from taxonomy.secondary_muscle_groups
  );

alter table public.exercises enable trigger set_exercises_updated_at;

do $$
begin
  if exists (
    select 1
    from exercise_taxonomy_backfill taxonomy
    join public.exercises exercise on exercise.slug = taxonomy.slug
    where exercise.primary_muscle_group is distinct from taxonomy.primary_muscle_group
      or exercise.secondary_muscle_groups is distinct from taxonomy.secondary_muscle_groups
  ) then
    raise exception 'Exercise taxonomy backfill verification failed.';
  end if;
end
$$;

commit;
