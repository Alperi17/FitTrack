begin;

create or replace function public.join_program_template(p_template_id uuid)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_template public.program_templates%rowtype;
  v_program_id uuid;
  v_weekdays smallint[];
begin
  if v_user_id is null then
    raise exception 'Authentication is required.' using errcode = '42501';
  end if;

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(v_user_id::text, 0)
  );

  select *
  into v_template
  from public.program_templates
  where id = p_template_id
    and is_active;

  if not found then
    raise exception 'Program template was not found.' using errcode = 'P0002';
  end if;

  select id
  into v_program_id
  from public.user_programs
  where user_id = v_user_id
    and source_template_id = p_template_id
    and is_active
  limit 1;

  if found then
    return v_program_id;
  end if;

  if exists (
    select 1
    from public.workout_sessions as session
    where session.user_id = v_user_id
      and session.status = 'in_progress'
  ) then
    raise exception 'active_workout_exists'
      using errcode = 'P0001',
      detail = 'Complete or cancel the active workout before changing programs.';
  end if;

  update public.user_programs
  set is_active = false,
      updated_at = now()
  where user_id = v_user_id
    and is_active;

  v_weekdays := case v_template.days_per_week
    when 1 then array[1]::smallint[]
    when 2 then array[1, 4]::smallint[]
    when 3 then array[1, 3, 5]::smallint[]
    when 4 then array[1, 2, 4, 5]::smallint[]
    when 5 then array[1, 2, 3, 4, 5]::smallint[]
    when 6 then array[1, 2, 3, 4, 5, 6]::smallint[]
    else array[1, 2, 3, 4, 5, 6, 7]::smallint[]
  end;

  insert into public.user_programs (
    user_id,
    source_template_id,
    name,
    description,
    schedule_enabled,
    is_active
  ) values (
    v_user_id,
    v_template.id,
    v_template.title,
    v_template.description,
    true,
    true
  )
  returning id into v_program_id;

  insert into public.user_program_days (
    user_program_id,
    day_number,
    title,
    scheduled_weekday
  )
  select
    v_program_id,
    template_day.day_number,
    template_day.title,
    v_weekdays[template_day.day_number]
  from public.program_template_days template_day
  where template_day.program_template_id = p_template_id
  order by template_day.day_number;

  insert into public.user_program_exercises (
    user_program_day_id,
    exercise_id,
    sort_order,
    target_sets,
    target_reps_min,
    target_reps_max,
    target_duration_seconds,
    target_distance_km,
    rest_seconds,
    notes
  )
  select
    user_day.id,
    template_exercise.exercise_id,
    template_exercise.sort_order,
    template_exercise.target_sets,
    template_exercise.target_reps_min,
    template_exercise.target_reps_max,
    template_exercise.target_duration_seconds,
    template_exercise.target_distance_km,
    template_exercise.rest_seconds,
    template_exercise.notes
  from public.program_template_days template_day
  join public.program_template_exercises template_exercise
    on template_exercise.program_template_day_id = template_day.id
  join public.user_program_days user_day
    on user_day.user_program_id = v_program_id
    and user_day.day_number = template_day.day_number
  where template_day.program_template_id = p_template_id
  order by template_day.day_number, template_exercise.sort_order;

  return v_program_id;
end;
$$;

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

  perform pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtextextended(v_user_id::text, 0)
  );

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

revoke all on function public.join_program_template(uuid) from public, anon;
grant execute on function public.join_program_template(uuid) to authenticated;

revoke all on function public.start_workout_session(uuid) from public, anon;
grant execute on function public.start_workout_session(uuid) to authenticated;

commit;
