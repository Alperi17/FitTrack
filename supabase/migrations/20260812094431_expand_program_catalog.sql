begin;

alter table public.program_templates
add column if not exists split_type text;

update public.program_templates
set split_type = case slug
  when 'beginner-full-body' then 'full_body'
  when 'muscle-gain-ppl' then 'push_pull_legs'
  when 'weight-loss-starter' then 'full_body'
  when 'strength-foundation' then 'strength'
  else coalesce(split_type, 'full_body')
end
where split_type is null
   or slug in (
     'beginner-full-body',
     'muscle-gain-ppl',
     'weight-loss-starter',
     'strength-foundation'
   );

alter table public.program_templates
alter column split_type set default 'full_body';

alter table public.program_templates
alter column split_type set not null;

do $$
begin
  if not exists (
    select 1
    from pg_constraint
    where conname = 'program_templates_split_type_check'
      and conrelid = 'public.program_templates'::regclass
  ) then
    alter table public.program_templates
    add constraint program_templates_split_type_check
    check (
      split_type in (
        'full_body',
        'push_pull_legs',
        'upper_lower',
        'body_part',
        'strength',
        'hybrid'
      )
    );
  end if;
end
$$;

insert into public.program_templates (
  title,
  slug,
  description,
  goal,
  level,
  days_per_week,
  split_type,
  equipment_requirements
)
values
  (
    'Upper Lower Başlangıç',
    'upper-lower-baslangic-4',
    'Temel üst ve alt vücut hareketlerini haftada dört güne dengeli dağıtan başlangıç programı.',
    'general_fitness',
    'beginner',
    4,
    'upper_lower',
    array['Dumbbell', 'Barbell', 'Kablo', 'Makine']
  ),
  (
    'Upper Lower Hipertrofi',
    'upper-lower-hipertrofi-4',
    'Kas gelişimi için üst ve alt vücudu iki farklı uyaranla haftada iki kez çalıştıran program.',
    'muscle_gain',
    'intermediate',
    4,
    'upper_lower',
    array['Dumbbell', 'Barbell', 'Kablo', 'Makine']
  ),
  (
    'PPL + Upper Lower',
    'ppl-upper-lower-5',
    'Push, pull ve legs günlerini üst ve alt vücut günleriyle birleştiren beş günlük hibrit program.',
    'muscle_gain',
    'intermediate',
    5,
    'hybrid',
    array['Dumbbell', 'Barbell', 'Kablo', 'Makine', 'Barfiks Demiri']
  ),
  (
    'Bölgesel Hipertrofi',
    'bolgesel-hipertrofi-5',
    'Her antrenmanda belirli kas gruplarına odaklanan, hacim dengesi kurulmuş beş günlük program.',
    'muscle_gain',
    'advanced',
    5,
    'body_part',
    array['Dumbbell', 'Barbell', 'Kablo', 'Makine']
  ),
  (
    'Push Pull Legs Çift Döngü',
    'ppl-cift-dongu-6',
    'Push, pull ve legs düzenini farklı hareket seçimleriyle haftada iki kez uygulayan ileri program.',
    'muscle_gain',
    'advanced',
    6,
    'push_pull_legs',
    array['Dumbbell', 'Barbell', 'Kablo', 'Makine', 'Barfiks Demiri']
  ),
  (
    'Hibrit Güç ve Hipertrofi',
    'hibrit-guc-hipertrofi-6',
    'Haftanın ilk yarısında temel kuvveti, ikinci yarısında kas gelişimini öne çıkaran altı günlük program.',
    'strength_gain',
    'advanced',
    6,
    'hybrid',
    array['Dumbbell', 'Barbell', 'Kablo', 'Makine', 'Barfiks Demiri']
  )
on conflict (slug) do update
set
  title = excluded.title,
  description = excluded.description,
  goal = excluded.goal,
  level = excluded.level,
  days_per_week = excluded.days_per_week,
  split_type = excluded.split_type,
  equipment_requirements = excluded.equipment_requirements,
  is_active = true,
  updated_at = now();

with seed(program_slug, day_number, title, description) as (
  values
    ('upper-lower-baslangic-4', 1, 'Gün 1 - Üst Vücut A', 'Temel yatay itiş ve çekiş hareketleri.'),
    ('upper-lower-baslangic-4', 2, 'Gün 2 - Alt Vücut A', 'Squat kalıbı, arka bacak ve core çalışması.'),
    ('upper-lower-baslangic-4', 3, 'Gün 3 - Üst Vücut B', 'Dikey itiş ve çekiş ile dengeli üst vücut çalışması.'),
    ('upper-lower-baslangic-4', 4, 'Gün 4 - Alt Vücut B', 'Tek taraflı bacak, kalça ve baldır çalışması.'),
    ('upper-lower-hipertrofi-4', 1, 'Gün 1 - Upper A', 'Göğüs ve sırt ağırlıklı üst vücut hacmi.'),
    ('upper-lower-hipertrofi-4', 2, 'Gün 2 - Lower A', 'Ön bacak ve arka bacak dengeli alt vücut hacmi.'),
    ('upper-lower-hipertrofi-4', 3, 'Gün 3 - Upper B', 'Omuz ve kol desteğiyle ikinci üst vücut uyaranı.'),
    ('upper-lower-hipertrofi-4', 4, 'Gün 4 - Lower B', 'Kalça ve arka zincir ağırlıklı alt vücut çalışması.'),
    ('ppl-upper-lower-5', 1, 'Gün 1 - Push', 'Göğüs, omuz ve arka kol.'),
    ('ppl-upper-lower-5', 2, 'Gün 2 - Pull', 'Sırt, arka omuz ve ön kol.'),
    ('ppl-upper-lower-5', 3, 'Gün 3 - Legs', 'Ön bacak, arka bacak, kalça ve baldır.'),
    ('ppl-upper-lower-5', 4, 'Gün 4 - Upper', 'Üst vücut bileşik hareketleri ve tamamlayıcı hacim.'),
    ('ppl-upper-lower-5', 5, 'Gün 5 - Lower', 'Alt vücut bileşik hareketleri ve core.'),
    ('bolgesel-hipertrofi-5', 1, 'Gün 1 - Göğüs ve Arka Kol', 'Göğüs press ve fly hareketleriyle arka kol desteği.'),
    ('bolgesel-hipertrofi-5', 2, 'Gün 2 - Sırt ve Ön Kol', 'Farklı çekiş açıları ve ön kol çalışması.'),
    ('bolgesel-hipertrofi-5', 3, 'Gün 3 - Bacak', 'Tüm alt vücuda dengeli hacim.'),
    ('bolgesel-hipertrofi-5', 4, 'Gün 4 - Omuz ve Core', 'Omuz başları ve gövde stabilitesi.'),
    ('bolgesel-hipertrofi-5', 5, 'Gün 5 - Üst Vücut Tamamlama', 'Göğüs ve sırt için orta yoğunluklu ek hacim.'),
    ('ppl-cift-dongu-6', 1, 'Gün 1 - Push A', 'Yatay itiş ağırlıklı push günü.'),
    ('ppl-cift-dongu-6', 2, 'Gün 2 - Pull A', 'Dikey çekiş ağırlıklı pull günü.'),
    ('ppl-cift-dongu-6', 3, 'Gün 3 - Legs A', 'Squat ağırlıklı bacak günü.'),
    ('ppl-cift-dongu-6', 4, 'Gün 4 - Push B', 'Dikey itiş ve göğüs izolasyonu.'),
    ('ppl-cift-dongu-6', 5, 'Gün 5 - Pull B', 'Yatay çekiş ve arka omuz çalışması.'),
    ('ppl-cift-dongu-6', 6, 'Gün 6 - Legs B', 'Arka zincir ve tek taraflı bacak çalışması.'),
    ('hibrit-guc-hipertrofi-6', 1, 'Gün 1 - Squat Güç', 'Squat odaklı düşük tekrar kuvvet günü.'),
    ('hibrit-guc-hipertrofi-6', 2, 'Gün 2 - Bench Güç', 'Bench press odaklı üst vücut kuvvet günü.'),
    ('hibrit-guc-hipertrofi-6', 3, 'Gün 3 - Deadlift Güç', 'Deadlift odaklı arka zincir kuvvet günü.'),
    ('hibrit-guc-hipertrofi-6', 4, 'Gün 4 - Push Hipertrofi', 'Orta tekrar aralığında itiş hacmi.'),
    ('hibrit-guc-hipertrofi-6', 5, 'Gün 5 - Pull Hipertrofi', 'Orta tekrar aralığında çekiş hacmi.'),
    ('hibrit-guc-hipertrofi-6', 6, 'Gün 6 - Legs Hipertrofi', 'Alt vücut kas gelişimi ve core çalışması.')
)
insert into public.program_template_days (
  program_template_id,
  day_number,
  title,
  description
)
select template.id, seed.day_number, seed.title, seed.description
from seed
join public.program_templates template on template.slug = seed.program_slug
on conflict (program_template_id, day_number) do update
set
  title = excluded.title,
  description = excluded.description,
  updated_at = now();

with seed(
  program_slug,
  day_number,
  sort_order,
  exercise_slug,
  target_sets,
  target_reps_min,
  target_reps_max,
  target_duration_seconds,
  target_distance_km,
  rest_seconds
) as (
  values
    ('upper-lower-baslangic-4', 1, 1, 'bench-press', 3, 8, 10, null, null, 90),
    ('upper-lower-baslangic-4', 1, 2, 'lat-pulldown', 3, 10, 12, null, null, 75),
    ('upper-lower-baslangic-4', 1, 3, 'dumbbell-shoulder-press', 3, 10, 12, null, null, 75),
    ('upper-lower-baslangic-4', 1, 4, 'seated-cable-row', 3, 10, 12, null, null, 75),
    ('upper-lower-baslangic-4', 1, 5, 'triceps-pushdown', 2, 12, 15, null, null, 60),
    ('upper-lower-baslangic-4', 2, 1, 'goblet-squat', 3, 10, 12, null, null, 90),
    ('upper-lower-baslangic-4', 2, 2, 'romanian-deadlift', 3, 10, 12, null, null, 90),
    ('upper-lower-baslangic-4', 2, 3, 'leg-press', 3, 10, 15, null, null, 90),
    ('upper-lower-baslangic-4', 2, 4, 'lying-leg-curl', 3, 10, 15, null, null, 60),
    ('upper-lower-baslangic-4', 2, 5, 'plank', 3, null, null, 30, null, 45),
    ('upper-lower-baslangic-4', 3, 1, 'incline-dumbbell-press', 3, 10, 12, null, null, 75),
    ('upper-lower-baslangic-4', 3, 2, 'one-arm-dumbbell-row', 3, 10, 12, null, null, 75),
    ('upper-lower-baslangic-4', 3, 3, 'machine-shoulder-press', 3, 10, 12, null, null, 75),
    ('upper-lower-baslangic-4', 3, 4, 'wide-grip-lat-pulldown', 3, 10, 12, null, null, 75),
    ('upper-lower-baslangic-4', 3, 5, 'hammer-curl', 2, 12, 15, null, null, 60),
    ('upper-lower-baslangic-4', 4, 1, 'front-squat', 3, 8, 10, null, null, 105),
    ('upper-lower-baslangic-4', 4, 2, 'hip-thrust', 3, 10, 12, null, null, 90),
    ('upper-lower-baslangic-4', 4, 3, 'bulgarian-split-squat', 3, 8, 10, null, null, 75),
    ('upper-lower-baslangic-4', 4, 4, 'seated-leg-curl', 3, 10, 15, null, null, 60),
    ('upper-lower-baslangic-4', 4, 5, 'standing-calf-raise', 3, 12, 15, null, null, 60),

    ('upper-lower-hipertrofi-4', 1, 1, 'incline-barbell-press', 4, 6, 10, null, null, 120),
    ('upper-lower-hipertrofi-4', 1, 2, 'chest-supported-row', 4, 8, 12, null, null, 90),
    ('upper-lower-hipertrofi-4', 1, 3, 'machine-chest-press', 3, 10, 12, null, null, 75),
    ('upper-lower-hipertrofi-4', 1, 4, 'neutral-grip-pulldown', 3, 10, 12, null, null, 75),
    ('upper-lower-hipertrofi-4', 1, 5, 'lateral-raise', 3, 12, 15, null, null, 60),
    ('upper-lower-hipertrofi-4', 2, 1, 'barbell-squat', 4, 6, 8, null, null, 150),
    ('upper-lower-hipertrofi-4', 2, 2, 'romanian-deadlift', 4, 8, 10, null, null, 120),
    ('upper-lower-hipertrofi-4', 2, 3, 'leg-press', 3, 10, 15, null, null, 90),
    ('upper-lower-hipertrofi-4', 2, 4, 'leg-extension', 3, 12, 15, null, null, 60),
    ('upper-lower-hipertrofi-4', 2, 5, 'lying-leg-curl', 3, 12, 15, null, null, 60),
    ('upper-lower-hipertrofi-4', 3, 1, 'bench-press', 4, 6, 8, null, null, 120),
    ('upper-lower-hipertrofi-4', 3, 2, 'barbell-row', 4, 8, 10, null, null, 120),
    ('upper-lower-hipertrofi-4', 3, 3, 'dumbbell-shoulder-press', 3, 8, 12, null, null, 90),
    ('upper-lower-hipertrofi-4', 3, 4, 'cable-crossover', 3, 12, 15, null, null, 60),
    ('upper-lower-hipertrofi-4', 3, 5, 'face-pull', 3, 12, 15, null, null, 60),
    ('upper-lower-hipertrofi-4', 4, 1, 'front-squat', 4, 6, 10, null, null, 135),
    ('upper-lower-hipertrofi-4', 4, 2, 'hip-thrust', 4, 8, 12, null, null, 120),
    ('upper-lower-hipertrofi-4', 4, 3, 'bulgarian-split-squat', 3, 10, 12, null, null, 90),
    ('upper-lower-hipertrofi-4', 4, 4, 'seated-leg-curl', 3, 10, 15, null, null, 75),
    ('upper-lower-hipertrofi-4', 4, 5, 'seated-calf-raise', 4, 12, 15, null, null, 60),

    ('ppl-upper-lower-5', 1, 1, 'bench-press', 4, 6, 8, null, null, 120),
    ('ppl-upper-lower-5', 1, 2, 'incline-dumbbell-press', 3, 8, 12, null, null, 90),
    ('ppl-upper-lower-5', 1, 3, 'overhead-press', 3, 6, 10, null, null, 120),
    ('ppl-upper-lower-5', 1, 4, 'lateral-raise', 3, 12, 15, null, null, 60),
    ('ppl-upper-lower-5', 1, 5, 'triceps-pushdown', 3, 10, 15, null, null, 60),
    ('ppl-upper-lower-5', 2, 1, 'pull-up', 4, 6, 10, null, null, 120),
    ('ppl-upper-lower-5', 2, 2, 'barbell-row', 4, 8, 10, null, null, 120),
    ('ppl-upper-lower-5', 2, 3, 'seated-cable-row', 3, 10, 12, null, null, 75),
    ('ppl-upper-lower-5', 2, 4, 'face-pull', 3, 12, 15, null, null, 60),
    ('ppl-upper-lower-5', 2, 5, 'barbell-curl', 3, 8, 12, null, null, 60),
    ('ppl-upper-lower-5', 3, 1, 'barbell-squat', 4, 6, 8, null, null, 150),
    ('ppl-upper-lower-5', 3, 2, 'romanian-deadlift', 3, 8, 10, null, null, 120),
    ('ppl-upper-lower-5', 3, 3, 'leg-press', 3, 10, 12, null, null, 90),
    ('ppl-upper-lower-5', 3, 4, 'lying-leg-curl', 3, 10, 15, null, null, 75),
    ('ppl-upper-lower-5', 3, 5, 'standing-calf-raise', 4, 12, 15, null, null, 60),
    ('ppl-upper-lower-5', 4, 1, 'incline-barbell-press', 3, 8, 10, null, null, 105),
    ('ppl-upper-lower-5', 4, 2, 'chest-supported-row', 3, 8, 12, null, null, 90),
    ('ppl-upper-lower-5', 4, 3, 'machine-shoulder-press', 3, 10, 12, null, null, 75),
    ('ppl-upper-lower-5', 4, 4, 'lat-pulldown', 3, 10, 12, null, null, 75),
    ('ppl-upper-lower-5', 4, 5, 'close-grip-bench-press', 3, 8, 10, null, null, 90),
    ('ppl-upper-lower-5', 5, 1, 'front-squat', 4, 6, 10, null, null, 135),
    ('ppl-upper-lower-5', 5, 2, 'hip-thrust', 4, 8, 12, null, null, 120),
    ('ppl-upper-lower-5', 5, 3, 'bulgarian-split-squat', 3, 10, 12, null, null, 90),
    ('ppl-upper-lower-5', 5, 4, 'seated-leg-curl', 3, 10, 15, null, null, 75),
    ('ppl-upper-lower-5', 5, 5, 'hanging-knee-raise', 3, 10, 15, null, null, 60),

    ('bolgesel-hipertrofi-5', 1, 1, 'bench-press', 4, 6, 10, null, null, 120),
    ('bolgesel-hipertrofi-5', 1, 2, 'incline-dumbbell-press', 4, 8, 12, null, null, 90),
    ('bolgesel-hipertrofi-5', 1, 3, 'pec-deck-fly', 3, 12, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 1, 4, 'close-grip-bench-press', 3, 8, 10, null, null, 90),
    ('bolgesel-hipertrofi-5', 1, 5, 'rope-overhead-triceps-extension', 3, 10, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 2, 1, 'pull-up', 4, 6, 10, null, null, 120),
    ('bolgesel-hipertrofi-5', 2, 2, 't-bar-row', 4, 8, 12, null, null, 105),
    ('bolgesel-hipertrofi-5', 2, 3, 'neutral-grip-pulldown', 3, 10, 12, null, null, 75),
    ('bolgesel-hipertrofi-5', 2, 4, 'cable-rear-delt-fly', 3, 12, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 2, 5, 'incline-dumbbell-curl', 3, 10, 12, null, null, 60),
    ('bolgesel-hipertrofi-5', 3, 1, 'barbell-squat', 4, 6, 10, null, null, 150),
    ('bolgesel-hipertrofi-5', 3, 2, 'romanian-deadlift', 4, 8, 10, null, null, 120),
    ('bolgesel-hipertrofi-5', 3, 3, 'leg-press', 4, 10, 15, null, null, 90),
    ('bolgesel-hipertrofi-5', 3, 4, 'lying-leg-curl', 3, 10, 15, null, null, 75),
    ('bolgesel-hipertrofi-5', 3, 5, 'standing-calf-raise', 4, 12, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 4, 1, 'overhead-press', 4, 6, 10, null, null, 120),
    ('bolgesel-hipertrofi-5', 4, 2, 'lateral-raise', 4, 12, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 4, 3, 'rear-delt-fly', 4, 12, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 4, 4, 'cable-upright-row', 3, 10, 12, null, null, 75),
    ('bolgesel-hipertrofi-5', 4, 5, 'cable-crunch', 3, 12, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 5, 1, 'machine-chest-press', 3, 10, 12, null, null, 75),
    ('bolgesel-hipertrofi-5', 5, 2, 'machine-seated-row', 3, 10, 12, null, null, 75),
    ('bolgesel-hipertrofi-5', 5, 3, 'dumbbell-fly', 3, 12, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 5, 4, 'straight-arm-pulldown', 3, 12, 15, null, null, 60),
    ('bolgesel-hipertrofi-5', 5, 5, 'face-pull', 3, 15, 20, null, null, 60),

    ('ppl-cift-dongu-6', 1, 1, 'bench-press', 4, 6, 8, null, null, 120),
    ('ppl-cift-dongu-6', 1, 2, 'incline-dumbbell-press', 3, 8, 12, null, null, 90),
    ('ppl-cift-dongu-6', 1, 3, 'overhead-press', 3, 6, 10, null, null, 120),
    ('ppl-cift-dongu-6', 1, 4, 'lateral-raise', 3, 12, 15, null, null, 60),
    ('ppl-cift-dongu-6', 1, 5, 'triceps-pushdown', 3, 10, 15, null, null, 60),
    ('ppl-cift-dongu-6', 2, 1, 'pull-up', 4, 6, 10, null, null, 120),
    ('ppl-cift-dongu-6', 2, 2, 'barbell-row', 4, 8, 10, null, null, 120),
    ('ppl-cift-dongu-6', 2, 3, 'seated-cable-row', 3, 10, 12, null, null, 75),
    ('ppl-cift-dongu-6', 2, 4, 'face-pull', 3, 12, 15, null, null, 60),
    ('ppl-cift-dongu-6', 2, 5, 'barbell-curl', 3, 8, 12, null, null, 60),
    ('ppl-cift-dongu-6', 3, 1, 'barbell-squat', 4, 6, 8, null, null, 150),
    ('ppl-cift-dongu-6', 3, 2, 'romanian-deadlift', 4, 8, 10, null, null, 120),
    ('ppl-cift-dongu-6', 3, 3, 'leg-press', 3, 10, 12, null, null, 90),
    ('ppl-cift-dongu-6', 3, 4, 'lying-leg-curl', 3, 10, 15, null, null, 75),
    ('ppl-cift-dongu-6', 3, 5, 'standing-calf-raise', 4, 12, 15, null, null, 60),
    ('ppl-cift-dongu-6', 4, 1, 'overhead-press', 4, 6, 8, null, null, 120),
    ('ppl-cift-dongu-6', 4, 2, 'machine-chest-press', 3, 10, 12, null, null, 75),
    ('ppl-cift-dongu-6', 4, 3, 'cable-crossover', 3, 12, 15, null, null, 60),
    ('ppl-cift-dongu-6', 4, 4, 'cable-lateral-raise', 3, 12, 15, null, null, 60),
    ('ppl-cift-dongu-6', 4, 5, 'overhead-triceps-extension', 3, 10, 12, null, null, 60),
    ('ppl-cift-dongu-6', 5, 1, 't-bar-row', 4, 6, 10, null, null, 120),
    ('ppl-cift-dongu-6', 5, 2, 'wide-grip-lat-pulldown', 4, 8, 12, null, null, 90),
    ('ppl-cift-dongu-6', 5, 3, 'chest-supported-row', 3, 10, 12, null, null, 75),
    ('ppl-cift-dongu-6', 5, 4, 'reverse-pec-deck', 3, 12, 15, null, null, 60),
    ('ppl-cift-dongu-6', 5, 5, 'hammer-curl', 3, 10, 12, null, null, 60),
    ('ppl-cift-dongu-6', 6, 1, 'conventional-deadlift', 3, 4, 6, null, null, 180),
    ('ppl-cift-dongu-6', 6, 2, 'front-squat', 4, 8, 10, null, null, 135),
    ('ppl-cift-dongu-6', 6, 3, 'bulgarian-split-squat', 3, 10, 12, null, null, 90),
    ('ppl-cift-dongu-6', 6, 4, 'seated-leg-curl', 3, 10, 15, null, null, 75),
    ('ppl-cift-dongu-6', 6, 5, 'seated-calf-raise', 4, 12, 15, null, null, 60),

    ('hibrit-guc-hipertrofi-6', 1, 1, 'barbell-squat', 5, 3, 5, null, null, 180),
    ('hibrit-guc-hipertrofi-6', 1, 2, 'front-squat', 3, 5, 8, null, null, 150),
    ('hibrit-guc-hipertrofi-6', 1, 3, 'leg-press', 3, 8, 10, null, null, 120),
    ('hibrit-guc-hipertrofi-6', 1, 4, 'lying-leg-curl', 3, 8, 12, null, null, 75),
    ('hibrit-guc-hipertrofi-6', 1, 5, 'plank', 3, null, null, 45, null, 45),
    ('hibrit-guc-hipertrofi-6', 2, 1, 'bench-press', 5, 3, 5, null, null, 180),
    ('hibrit-guc-hipertrofi-6', 2, 2, 'overhead-press', 3, 5, 8, null, null, 150),
    ('hibrit-guc-hipertrofi-6', 2, 3, 'barbell-row', 4, 6, 8, null, null, 120),
    ('hibrit-guc-hipertrofi-6', 2, 4, 'close-grip-bench-press', 3, 6, 8, null, null, 120),
    ('hibrit-guc-hipertrofi-6', 2, 5, 'face-pull', 3, 12, 15, null, null, 60),
    ('hibrit-guc-hipertrofi-6', 3, 1, 'conventional-deadlift', 5, 2, 4, null, null, 210),
    ('hibrit-guc-hipertrofi-6', 3, 2, 'romanian-deadlift', 3, 5, 8, null, null, 150),
    ('hibrit-guc-hipertrofi-6', 3, 3, 'pull-up', 4, 5, 8, null, null, 120),
    ('hibrit-guc-hipertrofi-6', 3, 4, 'hip-thrust', 3, 6, 10, null, null, 120),
    ('hibrit-guc-hipertrofi-6', 3, 5, 'dead-bug', 3, 8, 10, null, null, 45),
    ('hibrit-guc-hipertrofi-6', 4, 1, 'incline-dumbbell-press', 4, 8, 12, null, null, 90),
    ('hibrit-guc-hipertrofi-6', 4, 2, 'machine-chest-press', 3, 10, 15, null, null, 75),
    ('hibrit-guc-hipertrofi-6', 4, 3, 'dumbbell-shoulder-press', 3, 8, 12, null, null, 90),
    ('hibrit-guc-hipertrofi-6', 4, 4, 'lateral-raise', 4, 12, 15, null, null, 60),
    ('hibrit-guc-hipertrofi-6', 4, 5, 'triceps-pushdown', 3, 10, 15, null, null, 60),
    ('hibrit-guc-hipertrofi-6', 5, 1, 'neutral-grip-pulldown', 4, 8, 12, null, null, 90),
    ('hibrit-guc-hipertrofi-6', 5, 2, 'chest-supported-row', 4, 8, 12, null, null, 90),
    ('hibrit-guc-hipertrofi-6', 5, 3, 'seated-cable-row', 3, 10, 15, null, null, 75),
    ('hibrit-guc-hipertrofi-6', 5, 4, 'rear-delt-fly', 3, 12, 15, null, null, 60),
    ('hibrit-guc-hipertrofi-6', 5, 5, 'incline-dumbbell-curl', 3, 10, 12, null, null, 60),
    ('hibrit-guc-hipertrofi-6', 6, 1, 'front-squat', 4, 8, 12, null, null, 120),
    ('hibrit-guc-hipertrofi-6', 6, 2, 'hip-thrust', 4, 8, 12, null, null, 120),
    ('hibrit-guc-hipertrofi-6', 6, 3, 'walking-lunge', 3, 10, 12, null, null, 90),
    ('hibrit-guc-hipertrofi-6', 6, 4, 'seated-leg-curl', 3, 10, 15, null, null, 75),
    ('hibrit-guc-hipertrofi-6', 6, 5, 'hanging-knee-raise', 3, 10, 15, null, null, 60)
)
insert into public.program_template_exercises (
  program_template_day_id,
  exercise_id,
  sort_order,
  target_sets,
  target_reps_min,
  target_reps_max,
  target_duration_seconds,
  target_distance_km,
  rest_seconds
)
select
  template_day.id,
  exercise.id,
  seed.sort_order,
  seed.target_sets,
  seed.target_reps_min,
  seed.target_reps_max,
  seed.target_duration_seconds,
  seed.target_distance_km::numeric,
  seed.rest_seconds
from seed
join public.program_templates template on template.slug = seed.program_slug
join public.program_template_days template_day
  on template_day.program_template_id = template.id
  and template_day.day_number = seed.day_number
join public.exercises exercise on exercise.slug = seed.exercise_slug
on conflict (program_template_day_id, sort_order) do update
set
  exercise_id = excluded.exercise_id,
  target_sets = excluded.target_sets,
  target_reps_min = excluded.target_reps_min,
  target_reps_max = excluded.target_reps_max,
  target_duration_seconds = excluded.target_duration_seconds,
  target_distance_km = excluded.target_distance_km,
  rest_seconds = excluded.rest_seconds,
  updated_at = now();

commit;
