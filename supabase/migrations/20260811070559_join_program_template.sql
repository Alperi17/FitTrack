begin;

create unique index if not exists user_programs_one_active_per_user_idx
  on public.user_programs (user_id)
  where is_active;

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

revoke execute on function public.join_program_template(uuid)
from public, anon;

grant execute on function public.join_program_template(uuid)
to authenticated;

commit;
