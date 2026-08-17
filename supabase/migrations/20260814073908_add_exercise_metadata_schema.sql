begin;

alter table public.exercises
  add column difficulty text,
  add column instructions text[];

alter table public.exercises
  add constraint exercises_difficulty_check
    check (
      difficulty is null
      or difficulty in ('beginner', 'intermediate', 'advanced')
    ),
  add constraint exercises_instructions_not_empty_check
    check (instructions is null or cardinality(instructions) > 0);

commit;
