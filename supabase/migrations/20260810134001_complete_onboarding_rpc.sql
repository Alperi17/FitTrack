begin;

create or replace function public.complete_onboarding(
  p_display_name text,
  p_gender text,
  p_birth_date date,
  p_height_cm numeric,
  p_current_weight_kg numeric,
  p_target_weight_kg numeric,
  p_main_goal text,
  p_training_level text,
  p_weekly_training_frequency smallint,
  p_equipment_access text[],
  p_daily_activity_level text,
  p_bmr_estimate numeric,
  p_tdee_estimate numeric,
  p_daily_calorie_target integer,
  p_protein_target_g numeric,
  p_carbohydrate_target_g numeric,
  p_fat_target_g numeric,
  p_water_target_ml integer
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_user_id uuid := (select auth.uid());
  v_was_completed boolean;
begin
  if v_user_id is null then
    raise exception 'Authentication is required.' using errcode = '42501';
  end if;

  select onboarding_completed_at is not null
  into v_was_completed
  from public.profiles
  where user_id = v_user_id;

  update public.profiles
  set display_name = nullif(trim(p_display_name), ''),
      gender = p_gender,
      birth_date = p_birth_date,
      height_cm = p_height_cm,
      onboarding_completed_at = coalesce(onboarding_completed_at, now())
  where user_id = v_user_id;

  if not found then
    raise exception 'User profile was not initialized.' using errcode = 'P0002';
  end if;

  update public.user_targets
  set target_weight_kg = p_target_weight_kg,
      main_goal = p_main_goal,
      training_level = p_training_level,
      weekly_training_frequency = p_weekly_training_frequency,
      equipment_access = p_equipment_access,
      daily_activity_level = p_daily_activity_level,
      bmr_estimate = p_bmr_estimate,
      tdee_estimate = p_tdee_estimate,
      calculation_method = 'mifflin_st_jeor',
      suggested_daily_calories = p_daily_calorie_target,
      daily_calorie_target = p_daily_calorie_target,
      protein_target_g = p_protein_target_g,
      carbohydrate_target_g = p_carbohydrate_target_g,
      fat_target_g = p_fat_target_g,
      calorie_target_is_manual = false,
      macro_targets_are_manual = false,
      water_target_ml = p_water_target_ml
  where user_id = v_user_id;

  if not found then
    raise exception 'User targets were not initialized.' using errcode = 'P0002';
  end if;

  if not coalesce(v_was_completed, false) then
    insert into public.body_measurements (
      user_id,
      measurement_type,
      value,
      unit,
      notes
    ) values (
      v_user_id,
      'weight',
      p_current_weight_kg,
      'kg',
      'onboarding'
    );
  end if;
end;
$$;

revoke execute on function public.complete_onboarding(
  text, text, date, numeric, numeric, numeric, text, text, smallint,
  text[], text, numeric, numeric, integer, numeric, numeric, numeric, integer
) from public, anon;

grant execute on function public.complete_onboarding(
  text, text, date, numeric, numeric, numeric, text, text, smallint,
  text[], text, numeric, numeric, integer, numeric, numeric, numeric, integer
) to authenticated;

commit;
