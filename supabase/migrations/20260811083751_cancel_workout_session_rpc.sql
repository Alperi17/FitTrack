create or replace function public.cancel_workout_session(
  p_workout_session_id uuid
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_session_id uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required';
  end if;

  update public.workout_sessions
  set
    status = 'cancelled',
    ended_at = greatest(now(), started_at)
  where id = p_workout_session_id
    and user_id = v_user_id
    and status = 'in_progress'
  returning id into v_session_id;

  if v_session_id is null then
    raise exception 'Workout session not found or not in progress';
  end if;

  return v_session_id;
end;
$$;

revoke all on function public.cancel_workout_session(uuid) from public;
revoke all on function public.cancel_workout_session(uuid) from anon;
grant execute on function public.cancel_workout_session(uuid) to authenticated;
