alter table public.personal_records
  drop constraint personal_records_record_type_check,
  add constraint personal_records_record_type_check check (
    record_type in (
      'max_weight',
      'max_reps',
      'max_volume',
      'max_duration',
      'max_distance',
      'fastest_time',
      'longest_distance'
    )
  );

create or replace function public.complete_workout_session(
  p_workout_session_id uuid
)
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_started_at timestamptz;
  v_ended_at timestamptz := now();
  v_status text;
  v_total_sets integer;
  v_total_volume numeric;
  v_new_pr_count integer;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select session.started_at, session.status
    into v_started_at, v_status
  from public.workout_sessions as session
  where session.id = p_workout_session_id
    and session.user_id = v_user_id
  for update;

  if v_started_at is null then
    raise exception 'Workout session not found';
  end if;

  if v_status <> 'in_progress' then
    raise exception 'Workout session is not in progress';
  end if;

  select
    count(*)::integer,
    coalesce(
      sum(
        coalesce(workout_set.weight_kg, 0)
        * coalesce(workout_set.reps, 0)
      ),
      0
    )
    into v_total_sets, v_total_volume
  from public.workout_sets as workout_set
  join public.workout_session_exercises as session_exercise
    on session_exercise.id = workout_set.workout_session_exercise_id
  where session_exercise.workout_session_id = p_workout_session_id
    and workout_set.is_completed;

  if v_total_sets = 0 then
    raise exception 'Complete at least one set before finishing';
  end if;

  update public.workout_sessions
  set
    status = 'completed',
    ended_at = v_ended_at,
    updated_at = v_ended_at
  where id = p_workout_session_id;

  with completed_sets as (
    select
      workout_set.id as workout_set_id,
      session_exercise.exercise_id,
      workout_set.weight_kg,
      workout_set.reps,
      workout_set.duration_seconds,
      workout_set.distance_km,
      coalesce(workout_set.completed_at, v_ended_at) as achieved_at
    from public.workout_sets as workout_set
    join public.workout_session_exercises as session_exercise
      on session_exercise.id = workout_set.workout_session_exercise_id
    where session_exercise.workout_session_id = p_workout_session_id
      and workout_set.is_completed
  ),
  candidates as (
    (
      select distinct on (exercise_id)
        exercise_id,
        workout_set_id,
        'max_weight'::text as record_type,
        weight_kg::numeric as value,
        'kg'::text as unit,
        achieved_at
      from completed_sets
      where weight_kg is not null
      order by exercise_id, weight_kg desc, achieved_at asc
    )
    union all
    (
      select distinct on (exercise_id)
        exercise_id,
        workout_set_id,
        'max_reps'::text,
        reps::numeric,
        'reps'::text,
        achieved_at
      from completed_sets
      where reps is not null
      order by exercise_id, reps desc, achieved_at asc
    )
    union all
    (
      select distinct on (exercise_id)
        exercise_id,
        workout_set_id,
        'max_volume'::text,
        (weight_kg * reps)::numeric,
        'kg_reps'::text,
        achieved_at
      from completed_sets
      where weight_kg is not null and reps is not null
      order by exercise_id, (weight_kg * reps) desc, achieved_at asc
    )
    union all
    (
      select distinct on (exercise_id)
        exercise_id,
        workout_set_id,
        'max_duration'::text,
        duration_seconds::numeric,
        'seconds'::text,
        achieved_at
      from completed_sets
      where duration_seconds is not null and duration_seconds > 0
      order by exercise_id, duration_seconds desc, achieved_at asc
    )
    union all
    (
      select distinct on (exercise_id)
        exercise_id,
        workout_set_id,
        'max_distance'::text,
        distance_km::numeric,
        'km'::text,
        achieved_at
      from completed_sets
      where distance_km is not null
      order by exercise_id, distance_km desc, achieved_at asc
    )
    union all
    (
      select distinct on (exercise_id)
        exercise_id,
        workout_set_id,
        'fastest_time'::text,
        duration_seconds::numeric,
        'seconds'::text,
        achieved_at
      from completed_sets
      where duration_seconds is not null and duration_seconds > 0
      order by exercise_id, duration_seconds asc, achieved_at asc
    )
    union all
    (
      select distinct on (exercise_id)
        exercise_id,
        workout_set_id,
        'longest_distance'::text,
        distance_km::numeric,
        'km'::text,
        achieved_at
      from completed_sets
      where distance_km is not null
      order by exercise_id, distance_km desc, achieved_at asc
    )
  ),
  inserted_records as (
    insert into public.personal_records (
      user_id,
      exercise_id,
      workout_set_id,
      record_type,
      value,
      unit,
      achieved_at
    )
    select
      v_user_id,
      candidate.exercise_id,
      candidate.workout_set_id,
      candidate.record_type,
      candidate.value,
      candidate.unit,
      candidate.achieved_at
    from candidates as candidate
    where not exists (
      select 1
      from public.personal_records as previous
      where previous.user_id = v_user_id
        and previous.exercise_id = candidate.exercise_id
        and previous.record_type = candidate.record_type
        and (
          (
            candidate.record_type = 'fastest_time'
            and previous.value <= candidate.value
          )
          or (
            candidate.record_type <> 'fastest_time'
            and previous.value >= candidate.value
          )
        )
    )
    returning 1
  )
  select count(*)::integer
    into v_new_pr_count
  from inserted_records;

  return jsonb_build_object(
    'session_id', p_workout_session_id,
    'duration_seconds', greatest(
      extract(epoch from (v_ended_at - v_started_at))::integer,
      0
    ),
    'total_sets', v_total_sets,
    'total_volume_kg', v_total_volume,
    'new_pr_count', v_new_pr_count
  );
end;
$$;
