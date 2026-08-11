begin;

create function public._fittrack_repair_legacy_utf8(value text)
returns text
language plpgsql
immutable
strict
set search_path = ''
as $$
begin
  if value !~ '[ÃÄÅÂ]' then
    return value;
  end if;

  begin
    return convert_from(convert_to(value, 'WIN1252'), 'UTF8');
  exception
    when character_not_in_repertoire or untranslatable_character then
      return value;
  end;
end;
$$;

update public.profiles
set display_name = public._fittrack_repair_legacy_utf8(display_name)
where display_name ~ '[ÃÄÅÂ]';

update public.exercises
set
  name = public._fittrack_repair_legacy_utf8(name),
  primary_muscle_group = public._fittrack_repair_legacy_utf8(primary_muscle_group),
  secondary_muscle_groups = array(
    select public._fittrack_repair_legacy_utf8(item)
    from unnest(secondary_muscle_groups) with ordinality as values_with_order(item, position)
    order by position
  ),
  equipment = public._fittrack_repair_legacy_utf8(equipment),
  description = public._fittrack_repair_legacy_utf8(description)
where concat_ws(
  ' ',
  name,
  primary_muscle_group,
  array_to_string(secondary_muscle_groups, ' '),
  equipment,
  description
) ~ '[ÃÄÅÂ]';

update public.program_templates
set
  title = public._fittrack_repair_legacy_utf8(title),
  description = public._fittrack_repair_legacy_utf8(description),
  equipment_requirements = array(
    select public._fittrack_repair_legacy_utf8(item)
    from unnest(equipment_requirements) with ordinality as values_with_order(item, position)
    order by position
  )
where concat_ws(
  ' ',
  title,
  description,
  array_to_string(equipment_requirements, ' ')
) ~ '[ÃÄÅÂ]';

update public.program_template_days
set
  title = public._fittrack_repair_legacy_utf8(title),
  description = public._fittrack_repair_legacy_utf8(description)
where concat_ws(' ', title, description) ~ '[ÃÄÅÂ]';

update public.program_template_exercises
set notes = public._fittrack_repair_legacy_utf8(notes)
where notes ~ '[ÃÄÅÂ]';

update public.user_programs
set
  name = public._fittrack_repair_legacy_utf8(name),
  description = public._fittrack_repair_legacy_utf8(description)
where concat_ws(' ', name, description) ~ '[ÃÄÅÂ]';

update public.user_program_days
set title = public._fittrack_repair_legacy_utf8(title)
where title ~ '[ÃÄÅÂ]';

update public.user_program_exercises
set notes = public._fittrack_repair_legacy_utf8(notes)
where notes ~ '[ÃÄÅÂ]';

update public.workout_sessions
set
  title = public._fittrack_repair_legacy_utf8(title),
  program_name_snapshot = public._fittrack_repair_legacy_utf8(program_name_snapshot),
  day_name_snapshot = public._fittrack_repair_legacy_utf8(day_name_snapshot),
  notes = public._fittrack_repair_legacy_utf8(notes)
where concat_ws(
  ' ',
  title,
  program_name_snapshot,
  day_name_snapshot,
  notes
) ~ '[ÃÄÅÂ]';

update public.workout_session_exercises
set
  exercise_name_snapshot = public._fittrack_repair_legacy_utf8(exercise_name_snapshot),
  notes = public._fittrack_repair_legacy_utf8(notes)
where concat_ws(' ', exercise_name_snapshot, notes) ~ '[ÃÄÅÂ]';

update public.meal_types
set name = public._fittrack_repair_legacy_utf8(name)
where name ~ '[ÃÄÅÂ]';

update public.foods
set
  name = public._fittrack_repair_legacy_utf8(name),
  brand = public._fittrack_repair_legacy_utf8(brand)
where concat_ws(' ', name, brand) ~ '[ÃÄÅÂ]';

update public.food_entries
set food_name_snapshot = public._fittrack_repair_legacy_utf8(food_name_snapshot)
where food_name_snapshot ~ '[ÃÄÅÂ]';

update public.body_measurements
set notes = public._fittrack_repair_legacy_utf8(notes)
where notes ~ '[ÃÄÅÂ]';

drop function public._fittrack_repair_legacy_utf8(text);

commit;
