begin;

alter table public.profiles enable row level security;
alter table public.user_targets enable row level security;
alter table public.user_access enable row level security;
alter table public.exercises enable row level security;
alter table public.exercise_media enable row level security;
alter table public.program_templates enable row level security;
alter table public.program_template_days enable row level security;
alter table public.program_template_exercises enable row level security;
alter table public.user_programs enable row level security;
alter table public.user_program_days enable row level security;
alter table public.user_program_exercises enable row level security;
alter table public.workout_sessions enable row level security;
alter table public.workout_session_exercises enable row level security;
alter table public.workout_sets enable row level security;
alter table public.meal_types enable row level security;
alter table public.foods enable row level security;
alter table public.food_entries enable row level security;
alter table public.favorite_foods enable row level security;
alter table public.water_entries enable row level security;
alter table public.body_measurements enable row level security;
alter table public.personal_records enable row level security;
alter table public.notification_preferences enable row level security;

revoke all on table
  public.profiles,
  public.user_targets,
  public.user_access,
  public.exercises,
  public.exercise_media,
  public.program_templates,
  public.program_template_days,
  public.program_template_exercises,
  public.user_programs,
  public.user_program_days,
  public.user_program_exercises,
  public.workout_sessions,
  public.workout_session_exercises,
  public.workout_sets,
  public.meal_types,
  public.foods,
  public.food_entries,
  public.favorite_foods,
  public.water_entries,
  public.body_measurements,
  public.personal_records,
  public.notification_preferences
from anon;

revoke all on table
  public.exercises,
  public.exercise_media,
  public.program_templates,
  public.program_template_days,
  public.program_template_exercises
from authenticated;

grant select on table
  public.exercises,
  public.exercise_media,
  public.program_templates,
  public.program_template_days,
  public.program_template_exercises
to authenticated;

grant select, insert, update on table
  public.profiles,
  public.user_targets,
  public.notification_preferences
to authenticated;

grant select on table public.user_access to authenticated;

grant select, insert, update, delete on table
  public.user_programs,
  public.user_program_days,
  public.user_program_exercises,
  public.workout_sessions,
  public.workout_session_exercises,
  public.workout_sets,
  public.meal_types,
  public.foods,
  public.food_entries,
  public.water_entries,
  public.body_measurements,
  public.personal_records
to authenticated;

grant select, insert, delete on table public.favorite_foods to authenticated;

create policy profiles_select_own
on public.profiles for select
to authenticated
using (user_id = (select auth.uid()));

create policy profiles_insert_own
on public.profiles for insert
to authenticated
with check (user_id = (select auth.uid()));

create policy profiles_update_own
on public.profiles for update
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy user_targets_select_own
on public.user_targets for select
to authenticated
using (user_id = (select auth.uid()));

create policy user_targets_insert_own
on public.user_targets for insert
to authenticated
with check (user_id = (select auth.uid()));

create policy user_targets_update_own
on public.user_targets for update
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy user_access_select_own
on public.user_access for select
to authenticated
using (user_id = (select auth.uid()));

create policy exercises_select_active
on public.exercises for select
to authenticated
using (is_active);

create policy exercise_media_select_active
on public.exercise_media for select
to authenticated
using (
  is_active
  and exists (
    select 1
    from public.exercises exercise
    where exercise.id = exercise_media.exercise_id
      and exercise.is_active
  )
);

create policy program_templates_select_active
on public.program_templates for select
to authenticated
using (is_active);

create policy program_template_days_select_active_parent
on public.program_template_days for select
to authenticated
using (
  exists (
    select 1
    from public.program_templates template
    where template.id = program_template_days.program_template_id
      and template.is_active
  )
);

create policy program_template_exercises_select_active_parent
on public.program_template_exercises for select
to authenticated
using (
  exists (
    select 1
    from public.program_template_days template_day
    join public.program_templates template
      on template.id = template_day.program_template_id
    where template_day.id = program_template_exercises.program_template_day_id
      and template.is_active
  )
);

create policy user_programs_manage_own
on public.user_programs for all
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy user_program_days_manage_through_parent
on public.user_program_days for all
to authenticated
using (
  exists (
    select 1
    from public.user_programs program
    where program.id = user_program_days.user_program_id
      and program.user_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1
    from public.user_programs program
    where program.id = user_program_days.user_program_id
      and program.user_id = (select auth.uid())
  )
);

create policy user_program_exercises_manage_through_parent
on public.user_program_exercises for all
to authenticated
using (
  exists (
    select 1
    from public.user_program_days program_day
    join public.user_programs program
      on program.id = program_day.user_program_id
    where program_day.id = user_program_exercises.user_program_day_id
      and program.user_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1
    from public.user_program_days program_day
    join public.user_programs program
      on program.id = program_day.user_program_id
    where program_day.id = user_program_exercises.user_program_day_id
      and program.user_id = (select auth.uid())
  )
);

create policy workout_sessions_manage_own
on public.workout_sessions for all
to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and (
    user_program_day_id is null
    or exists (
      select 1
      from public.user_program_days program_day
      join public.user_programs program
        on program.id = program_day.user_program_id
      where program_day.id = workout_sessions.user_program_day_id
        and program.user_id = (select auth.uid())
    )
  )
);

create policy workout_session_exercises_manage_through_parent
on public.workout_session_exercises for all
to authenticated
using (
  exists (
    select 1
    from public.workout_sessions session
    where session.id = workout_session_exercises.workout_session_id
      and session.user_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1
    from public.workout_sessions session
    where session.id = workout_session_exercises.workout_session_id
      and session.user_id = (select auth.uid())
  )
);

create policy workout_sets_manage_through_parent
on public.workout_sets for all
to authenticated
using (
  exists (
    select 1
    from public.workout_session_exercises session_exercise
    join public.workout_sessions session
      on session.id = session_exercise.workout_session_id
    where session_exercise.id = workout_sets.workout_session_exercise_id
      and session.user_id = (select auth.uid())
  )
)
with check (
  exists (
    select 1
    from public.workout_session_exercises session_exercise
    join public.workout_sessions session
      on session.id = session_exercise.workout_session_id
    where session_exercise.id = workout_sets.workout_session_exercise_id
      and session.user_id = (select auth.uid())
  )
);

create policy meal_types_select_default_or_own
on public.meal_types for select
to authenticated
using ((is_default and is_active) or user_id = (select auth.uid()));

create policy meal_types_insert_custom
on public.meal_types for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and not is_default
  and slug is null
);

create policy meal_types_update_own
on public.meal_types for update
to authenticated
using (user_id = (select auth.uid()) and not is_default)
with check (
  user_id = (select auth.uid())
  and not is_default
  and slug is null
);

create policy meal_types_delete_own
on public.meal_types for delete
to authenticated
using (user_id = (select auth.uid()) and not is_default);

create policy foods_select_public_or_own
on public.foods for select
to authenticated
using ((source = 'public' and is_active) or user_id = (select auth.uid()));

create policy foods_insert_custom
on public.foods for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and source = 'custom'
  and slug is null
);

create policy foods_update_own_custom
on public.foods for update
to authenticated
using (user_id = (select auth.uid()) and source = 'custom')
with check (
  user_id = (select auth.uid())
  and source = 'custom'
  and slug is null
);

create policy foods_delete_own_custom
on public.foods for delete
to authenticated
using (user_id = (select auth.uid()) and source = 'custom');

create policy food_entries_select_own
on public.food_entries for select
to authenticated
using (user_id = (select auth.uid()));

create policy food_entries_insert_own
on public.food_entries for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.meal_types meal_type
    where meal_type.id = food_entries.meal_type_id
      and (meal_type.is_default or meal_type.user_id = (select auth.uid()))
  )
  and (
    food_id is null
    or exists (
      select 1
      from public.foods food
      where food.id = food_entries.food_id
        and (food.source = 'public' or food.user_id = (select auth.uid()))
    )
  )
);

create policy food_entries_update_own
on public.food_entries for update
to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.meal_types meal_type
    where meal_type.id = food_entries.meal_type_id
      and (meal_type.is_default or meal_type.user_id = (select auth.uid()))
  )
  and (
    food_id is null
    or exists (
      select 1
      from public.foods food
      where food.id = food_entries.food_id
        and (food.source = 'public' or food.user_id = (select auth.uid()))
    )
  )
);

create policy food_entries_delete_own
on public.food_entries for delete
to authenticated
using (user_id = (select auth.uid()));

create policy favorite_foods_select_own
on public.favorite_foods for select
to authenticated
using (user_id = (select auth.uid()));

create policy favorite_foods_insert_own_visible_food
on public.favorite_foods for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and exists (
    select 1
    from public.foods food
    where food.id = favorite_foods.food_id
      and (food.source = 'public' or food.user_id = (select auth.uid()))
  )
);

create policy favorite_foods_delete_own
on public.favorite_foods for delete
to authenticated
using (user_id = (select auth.uid()));

create policy water_entries_manage_own
on public.water_entries for all
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy body_measurements_manage_own
on public.body_measurements for all
to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and (
    (measurement_type = 'weight' and unit = 'kg')
    or (measurement_type <> 'weight' and unit = 'cm')
  )
);

create policy personal_records_select_own
on public.personal_records for select
to authenticated
using (user_id = (select auth.uid()));

create policy personal_records_insert_own
on public.personal_records for insert
to authenticated
with check (
  user_id = (select auth.uid())
  and (
    workout_set_id is null
    or exists (
      select 1
      from public.workout_sets workout_set
      join public.workout_session_exercises session_exercise
        on session_exercise.id = workout_set.workout_session_exercise_id
      join public.workout_sessions session
        on session.id = session_exercise.workout_session_id
      where workout_set.id = personal_records.workout_set_id
        and session.user_id = (select auth.uid())
    )
  )
);

create policy personal_records_update_own
on public.personal_records for update
to authenticated
using (user_id = (select auth.uid()))
with check (
  user_id = (select auth.uid())
  and (
    workout_set_id is null
    or exists (
      select 1
      from public.workout_sets workout_set
      join public.workout_session_exercises session_exercise
        on session_exercise.id = workout_set.workout_session_exercise_id
      join public.workout_sessions session
        on session.id = session_exercise.workout_session_id
      where workout_set.id = personal_records.workout_set_id
        and session.user_id = (select auth.uid())
    )
  )
);

create policy personal_records_delete_own
on public.personal_records for delete
to authenticated
using (user_id = (select auth.uid()));

create policy notification_preferences_select_own
on public.notification_preferences for select
to authenticated
using (user_id = (select auth.uid()));

create policy notification_preferences_insert_own
on public.notification_preferences for insert
to authenticated
with check (user_id = (select auth.uid()));

create policy notification_preferences_update_own
on public.notification_preferences for update
to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

commit;
