begin;

create extension if not exists pgcrypto;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create table public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  gender text check (gender in ('male', 'female', 'prefer_not_to_say')),
  birth_date date,
  height_cm numeric(5, 2) check (height_cm between 50 and 260),
  locale text not null default 'tr',
  timezone text not null default 'Europe/Istanbul',
  onboarding_completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_targets (
  user_id uuid primary key references auth.users(id) on delete cascade,
  target_weight_kg numeric(6, 2) check (target_weight_kg between 20 and 500),
  main_goal text check (
    main_goal in (
      'weight_loss',
      'weight_maintenance',
      'muscle_gain',
      'strength_gain',
      'general_fitness'
    )
  ),
  training_level text check (training_level in ('beginner', 'intermediate', 'advanced')),
  weekly_training_frequency smallint check (weekly_training_frequency between 1 and 7),
  equipment_access text[] not null default '{}',
  daily_activity_level text check (
    daily_activity_level in (
      'sedentary',
      'lightly_active',
      'moderately_active',
      'very_active',
      'extra_active'
    )
  ),
  bmr_estimate numeric(8, 2) check (bmr_estimate > 0),
  tdee_estimate numeric(8, 2) check (tdee_estimate > 0),
  calculation_method text not null default 'mifflin_st_jeor',
  suggested_daily_calories integer check (suggested_daily_calories between 500 and 15000),
  daily_calorie_target integer check (daily_calorie_target between 500 and 15000),
  protein_target_g numeric(7, 2) check (protein_target_g >= 0),
  carbohydrate_target_g numeric(7, 2) check (carbohydrate_target_g >= 0),
  fat_target_g numeric(7, 2) check (fat_target_g >= 0),
  calorie_target_is_manual boolean not null default false,
  macro_targets_are_manual boolean not null default false,
  water_target_ml integer not null default 2500 check (water_target_ml between 250 and 20000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_access (
  user_id uuid primary key references auth.users(id) on delete cascade,
  plan text not null default 'free' check (length(trim(plan)) > 0),
  status text not null default 'active' check (length(trim(status)) > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.exercises (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  primary_muscle_group text not null,
  secondary_muscle_groups text[] not null default '{}',
  equipment text not null,
  exercise_type text not null check (exercise_type in ('strength', 'cardio', 'mobility')),
  description text not null,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.exercise_media (
  id uuid primary key default gen_random_uuid(),
  exercise_id uuid not null references public.exercises(id) on delete cascade,
  media_type text not null check (media_type in ('image', 'gif', 'video')),
  storage_path text not null,
  thumbnail_path text,
  sort_order smallint not null default 0 check (sort_order >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (exercise_id, media_type, storage_path)
);

create table public.program_templates (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  slug text not null unique,
  description text not null,
  goal text not null check (
    goal in (
      'weight_loss',
      'weight_maintenance',
      'muscle_gain',
      'strength_gain',
      'general_fitness'
    )
  ),
  level text not null check (level in ('beginner', 'intermediate', 'advanced')),
  days_per_week smallint not null check (days_per_week between 1 and 7),
  equipment_requirements text[] not null default '{}',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.program_template_days (
  id uuid primary key default gen_random_uuid(),
  program_template_id uuid not null references public.program_templates(id) on delete cascade,
  day_number smallint not null check (day_number between 1 and 7),
  title text not null,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (program_template_id, day_number)
);

create table public.program_template_exercises (
  id uuid primary key default gen_random_uuid(),
  program_template_day_id uuid not null references public.program_template_days(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete restrict,
  sort_order smallint not null check (sort_order > 0),
  target_sets smallint check (target_sets between 1 and 20),
  target_reps_min smallint check (target_reps_min between 1 and 500),
  target_reps_max smallint check (target_reps_max between 1 and 500),
  target_duration_seconds integer check (target_duration_seconds > 0),
  target_distance_km numeric(8, 3) check (target_distance_km > 0),
  rest_seconds integer check (rest_seconds between 0 and 3600),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (program_template_day_id, sort_order),
  check (
    target_reps_max is null
    or target_reps_min is null
    or target_reps_max >= target_reps_min
  )
);

create table public.user_programs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  source_template_id uuid references public.program_templates(id) on delete set null,
  name text not null,
  description text,
  schedule_enabled boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.user_program_days (
  id uuid primary key default gen_random_uuid(),
  user_program_id uuid not null references public.user_programs(id) on delete cascade,
  day_number smallint not null check (day_number between 1 and 7),
  title text not null,
  scheduled_weekday smallint check (scheduled_weekday between 1 and 7),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_program_id, day_number)
);

create table public.user_program_exercises (
  id uuid primary key default gen_random_uuid(),
  user_program_day_id uuid not null references public.user_program_days(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete restrict,
  sort_order smallint not null check (sort_order > 0),
  target_sets smallint check (target_sets between 1 and 20),
  target_reps_min smallint check (target_reps_min between 1 and 500),
  target_reps_max smallint check (target_reps_max between 1 and 500),
  target_duration_seconds integer check (target_duration_seconds > 0),
  target_distance_km numeric(8, 3) check (target_distance_km > 0),
  rest_seconds integer check (rest_seconds between 0 and 3600),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (user_program_day_id, sort_order),
  check (
    target_reps_max is null
    or target_reps_min is null
    or target_reps_max >= target_reps_min
  )
);

create table public.workout_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  user_program_day_id uuid references public.user_program_days(id) on delete set null,
  title text not null,
  program_name_snapshot text,
  day_name_snapshot text,
  status text not null default 'in_progress' check (status in ('in_progress', 'completed', 'cancelled')),
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ended_at is null or ended_at >= started_at)
);

create table public.workout_session_exercises (
  id uuid primary key default gen_random_uuid(),
  workout_session_id uuid not null references public.workout_sessions(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete restrict,
  exercise_name_snapshot text not null,
  exercise_type_snapshot text not null check (exercise_type_snapshot in ('strength', 'cardio', 'mobility')),
  sort_order smallint not null check (sort_order > 0),
  rest_seconds integer check (rest_seconds between 0 and 3600),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (workout_session_id, sort_order)
);

create table public.workout_sets (
  id uuid primary key default gen_random_uuid(),
  workout_session_exercise_id uuid not null references public.workout_session_exercises(id) on delete cascade,
  set_number smallint not null check (set_number > 0),
  set_type text not null default 'working' check (set_type in ('warmup', 'working', 'drop', 'failure')),
  weight_kg numeric(7, 2) check (weight_kg >= 0),
  reps smallint check (reps >= 0),
  duration_seconds integer check (duration_seconds >= 0),
  distance_km numeric(9, 3) check (distance_km >= 0),
  is_completed boolean not null default false,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (workout_session_exercise_id, set_number),
  check (
    not is_completed
    or reps is not null
    or duration_seconds is not null
    or distance_km is not null
  )
);

create table public.meal_types (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  name text not null,
  slug text unique,
  sort_order smallint not null default 0 check (sort_order >= 0),
  is_default boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (is_default and user_id is null and slug is not null)
    or (not is_default and user_id is not null and slug is null)
  )
);

create table public.foods (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  name text not null,
  slug text unique,
  brand text,
  source text not null check (source in ('public', 'custom', 'ai')),
  serving_quantity numeric(9, 2) not null check (serving_quantity > 0),
  serving_unit text not null,
  calories numeric(9, 2) not null check (calories >= 0),
  protein_g numeric(8, 2) not null default 0 check (protein_g >= 0),
  carbohydrate_g numeric(8, 2) not null default 0 check (carbohydrate_g >= 0),
  fat_g numeric(8, 2) not null default 0 check (fat_g >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (
    (source = 'public' and user_id is null and slug is not null)
    or (source in ('custom', 'ai') and user_id is not null and slug is null)
  )
);

create table public.food_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  meal_type_id uuid not null references public.meal_types(id) on delete restrict,
  food_id uuid references public.foods(id) on delete set null,
  entry_date date not null default current_date,
  food_name_snapshot text not null,
  quantity numeric(10, 2) not null check (quantity > 0),
  unit_snapshot text not null,
  calories_snapshot numeric(9, 2) not null check (calories_snapshot >= 0),
  protein_g_snapshot numeric(8, 2) not null default 0 check (protein_g_snapshot >= 0),
  carbohydrate_g_snapshot numeric(8, 2) not null default 0 check (carbohydrate_g_snapshot >= 0),
  fat_g_snapshot numeric(8, 2) not null default 0 check (fat_g_snapshot >= 0),
  logged_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.favorite_foods (
  user_id uuid not null references auth.users(id) on delete cascade,
  food_id uuid not null references public.foods(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, food_id)
);

create table public.water_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  entry_date date not null default current_date,
  amount_ml integer not null check (amount_ml between 1 and 10000),
  logged_at timestamptz not null default now(),
  created_at timestamptz not null default now()
);

create table public.body_measurements (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  measurement_type text not null check (length(trim(measurement_type)) > 0),
  value numeric(8, 2) not null check (value > 0),
  unit text not null check (unit in ('kg', 'cm')),
  measured_at timestamptz not null default now(),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.personal_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  exercise_id uuid not null references public.exercises(id) on delete restrict,
  workout_set_id uuid references public.workout_sets(id) on delete set null,
  record_type text not null check (
    record_type in ('max_weight', 'max_reps', 'max_volume', 'fastest_time', 'longest_distance')
  ),
  value numeric(12, 3) not null check (value >= 0),
  unit text not null,
  achieved_at timestamptz not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.notification_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  workout_reminder_enabled boolean not null default false,
  workout_reminder_time time not null default '18:00',
  meal_reminder_enabled boolean not null default false,
  meal_reminder_time time not null default '20:00',
  daily_calorie_reminder_enabled boolean not null default false,
  daily_calorie_reminder_time time not null default '21:00',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index exercises_name_idx on public.exercises (lower(name));
create index exercise_media_exercise_id_idx on public.exercise_media (exercise_id);
create index program_templates_goal_level_idx on public.program_templates (goal, level) where is_active;
create index program_template_days_template_id_idx on public.program_template_days (program_template_id);
create index program_template_exercises_day_id_idx on public.program_template_exercises (program_template_day_id);
create index program_template_exercises_exercise_id_idx on public.program_template_exercises (exercise_id);
create index user_programs_user_id_idx on public.user_programs (user_id);
create index user_program_days_program_id_idx on public.user_program_days (user_program_id);
create index user_program_days_weekday_idx on public.user_program_days (scheduled_weekday) where scheduled_weekday is not null;
create index user_program_exercises_day_id_idx on public.user_program_exercises (user_program_day_id);
create index user_program_exercises_exercise_id_idx on public.user_program_exercises (exercise_id);
create index workout_sessions_user_started_at_idx on public.workout_sessions (user_id, started_at desc);
create index workout_sessions_program_day_idx on public.workout_sessions (user_program_day_id);
create index workout_session_exercises_session_id_idx on public.workout_session_exercises (workout_session_id);
create index workout_session_exercises_exercise_id_idx on public.workout_session_exercises (exercise_id);
create index workout_sets_session_exercise_id_idx on public.workout_sets (workout_session_exercise_id);
create unique index meal_types_user_name_unique_idx
  on public.meal_types (user_id, lower(name))
  where user_id is not null;
create index foods_name_idx on public.foods (lower(name)) where is_active;
create unique index foods_user_name_unique_idx
  on public.foods (user_id, lower(name))
  where user_id is not null;
create index food_entries_user_date_idx on public.food_entries (user_id, entry_date desc);
create index food_entries_meal_type_idx on public.food_entries (meal_type_id);
create index food_entries_food_idx on public.food_entries (food_id);
create index favorite_foods_food_idx on public.favorite_foods (food_id);
create index water_entries_user_date_idx on public.water_entries (user_id, entry_date desc);
create index body_measurements_user_type_date_idx
  on public.body_measurements (user_id, measurement_type, measured_at desc);
create index personal_records_user_exercise_date_idx
  on public.personal_records (user_id, exercise_id, achieved_at desc);
create index personal_records_workout_set_idx on public.personal_records (workout_set_id);

do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'profiles',
    'user_targets',
    'user_access',
    'exercises',
    'exercise_media',
    'program_templates',
    'program_template_days',
    'program_template_exercises',
    'user_programs',
    'user_program_days',
    'user_program_exercises',
    'workout_sessions',
    'workout_session_exercises',
    'workout_sets',
    'meal_types',
    'foods',
    'food_entries',
    'body_measurements',
    'personal_records',
    'notification_preferences'
  ]
  loop
    execute format(
      'create trigger set_%1$I_updated_at before update on public.%1$I for each row execute function public.set_updated_at()',
      table_name
    );
  end loop;
end;
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  insert into public.user_targets (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  insert into public.user_access (user_id, plan, status)
  values (new.id, 'free', 'active')
  on conflict (user_id) do nothing;

  insert into public.notification_preferences (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

insert into public.profiles (user_id)
select id from auth.users
on conflict (user_id) do nothing;

insert into public.user_targets (user_id)
select id from auth.users
on conflict (user_id) do nothing;

insert into public.user_access (user_id, plan, status)
select id, 'free', 'active' from auth.users
on conflict (user_id) do nothing;

insert into public.notification_preferences (user_id)
select id from auth.users
on conflict (user_id) do nothing;

drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

comment on column public.food_entries.food_name_snapshot is
  'Food degisse veya silinse bile gecmis kaydin gorunen adini korur.';
comment on column public.body_measurements.measurement_type is
  'V1: weight, waist, chest, arm, hip, leg. Yeni tipler schema degisikligi olmadan eklenebilir.';
comment on table public.user_access is
  'V1 erisim durumu. Odeme veya entitlement verisi icermez; kullanicilar bu tabloyu degistiremez.';

commit;
