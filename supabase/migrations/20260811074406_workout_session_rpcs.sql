create unique index workout_sessions_one_in_progress_per_user_idx
  on public.workout_sessions (user_id)
  where status = 'in_progress';

create or replace function public.start_workout_session(
  p_user_program_day_id uuid
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_session_id uuid;
  v_session_exercise_id uuid;
  v_program_name text;
  v_day_name text;
  v_set_number integer;
  planned record;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  select session.id
    into v_session_id
  from public.workout_sessions as session
  where session.user_id = v_user_id
    and session.status = 'in_progress'
  order by session.started_at desc
  limit 1;

  if v_session_id is not null then
    return v_session_id;
  end if;

  select program.name, program_day.title
    into v_program_name, v_day_name
  from public.user_program_days as program_day
  join public.user_programs as program
    on program.id = program_day.user_program_id
  where program_day.id = p_user_program_day_id
    and program.user_id = v_user_id
    and program.is_active;

  if v_program_name is null then
    raise exception 'Active program day not found';
  end if;

  insert into public.workout_sessions (
    user_id,
    user_program_day_id,
    title,
    program_name_snapshot,
    day_name_snapshot
  )
  values (
    v_user_id,
    p_user_program_day_id,
    v_day_name,
    v_program_name,
    v_day_name
  )
  returning id into v_session_id;

  for planned in
    select
      program_exercise.exercise_id,
      program_exercise.sort_order,
      program_exercise.target_sets,
      program_exercise.rest_seconds,
      program_exercise.notes,
      exercise.name,
      exercise.exercise_type
    from public.user_program_exercises as program_exercise
    join public.exercises as exercise
      on exercise.id = program_exercise.exercise_id
    where program_exercise.user_program_day_id = p_user_program_day_id
    order by program_exercise.sort_order
  loop
    insert into public.workout_session_exercises (
      workout_session_id,
      exercise_id,
      exercise_name_snapshot,
      exercise_type_snapshot,
      sort_order,
      rest_seconds,
      notes
    )
    values (
      v_session_id,
      planned.exercise_id,
      planned.name,
      planned.exercise_type,
      planned.sort_order,
      planned.rest_seconds,
      planned.notes
    )
    returning id into v_session_exercise_id;

    for v_set_number in 1..greatest(coalesce(planned.target_sets, 1), 1)
    loop
      insert into public.workout_sets (
        workout_session_exercise_id,
        set_number
      )
      values (v_session_exercise_id, v_set_number);
    end loop;
  end loop;

  return v_session_id;
end;
$$;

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
    coalesce(sum(coalesce(workout_set.weight_kg, 0) * coalesce(workout_set.reps, 0)), 0)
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
    'duration_seconds', greatest(extract(epoch from (v_ended_at - v_started_at))::integer, 0),
    'total_sets', v_total_sets,
    'total_volume_kg', v_total_volume,
    'new_pr_count', v_new_pr_count
  );
end;
$$;

revoke all on function public.start_workout_session(uuid) from public;
revoke all on function public.start_workout_session(uuid) from anon;
grant execute on function public.start_workout_session(uuid) to authenticated;

revoke all on function public.complete_workout_session(uuid) from public;
revoke all on function public.complete_workout_session(uuid) from anon;
grant execute on function public.complete_workout_session(uuid) to authenticated;
