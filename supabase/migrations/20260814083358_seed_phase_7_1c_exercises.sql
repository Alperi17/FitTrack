begin;

create temporary table phase_7_1c_exercise_seed (
  slug text primary key,
  name text not null,
  primary_muscle_group text not null,
  secondary_muscle_groups text[] not null,
  equipment text not null,
  exercise_type text not null,
  description text not null,
  difficulty text not null,
  instructions text[] not null
) on commit drop;

insert into phase_7_1c_exercise_seed (
  slug,
  name,
  primary_muscle_group,
  secondary_muscle_groups,
  equipment,
  exercise_type,
  description,
  difficulty,
  instructions
)
values
  (
    'wrist-curl',
    'Wrist Curl',
    'Ön Kol',
    array[]::text[],
    'Dumbbell',
    'strength',
    'Ön kolları destekleyip bilekleri kontrollü biçimde bükerek dumbbellları kaldırın.',
    'beginner',
    array[
      'Oturup ön kollarını uyluklarına dayandır ve avuçlarını yukarı çevir.',
      'Ön kollarını sabit tutarak bileklerinden dumbbellları yukarı kaldır.',
      'Bileklerini kontrollü biçimde aşağı indirerek başlangıca dön.'
    ]
  ),
  (
    'reverse-wrist-curl',
    'Reverse Wrist Curl',
    'Ön Kol',
    array[]::text[],
    'Dumbbell',
    'strength',
    'Avuçlar aşağı bakarken ön kolları sabit tutup bilekleri kontrollü kaldırın.',
    'beginner',
    array[
      'Oturup ön kollarını uyluklarına dayandır ve avuçlarını aşağı çevir.',
      'Ön kollarını kaldırmadan bileklerinden dumbbellları yukarı çek.',
      'Bileklerini yavaşça aşağı indirerek tam kontrole dön.'
    ]
  ),
  (
    'farmers-carry',
    'Farmer''s Carry',
    'Ön Kol',
    array['Sırt', 'Omuz', 'Karın'],
    'Dumbbell',
    'strength',
    'Ağır dumbbellları yanlarda taşıyarak kavrama gücünü ve gövde stabilitesini koruyun.',
    'intermediate',
    array[
      'Dumbbellları iki yanında tutup göğsünü açık ve omurganı nötr konumda tut.',
      'Karnını sıkıp kısa ve dengeli adımlarla ileri yürü.',
      'Omuzlarını aşağıda tutarak ağırlıkların sallanmasını önle.',
      'Belirlenen mesafede kontrollü biçimde dur ve ağırlıkları yere bırak.'
    ]
  ),
  (
    'dead-hang',
    'Dead Hang',
    'Ön Kol',
    array['Sırt', 'Omuz'],
    'Barfiks Demiri',
    'strength',
    'Barfiks demirinde kontrollü biçimde asılı kalarak kavrama dayanıklılığını çalıştırın.',
    'beginner',
    array[
      'Barı omuz genişliğinde kavrayıp ayaklarını yerden kaldır.',
      'Kollarını açık tutarken omuzlarını kulaklarından uzaklaştır.',
      'Gövdeni sallamadan düzenli nefes alıp belirlenen süre boyunca asılı kal.'
    ]
  ),
  (
    'cable-external-rotation',
    'Cable External Rotation',
    'Omuz',
    array['Sırt'],
    'Kablo',
    'strength',
    'Dirseği gövde yanında sabit tutup ön kolu kablo direncine karşı dışa döndürün.',
    'beginner',
    array[
      'Kabloyu dirsek hizasına ayarla ve istasyona yan dur.',
      'Dirseğini doksan derece büküp gövdene sabitleyerek tutacağı kavra.',
      'Üst kolunu oynatmadan ön kolunu kontrollü biçimde dışa döndür.',
      'Kablo gerilimini koruyarak başlangıç pozisyonuna dön.'
    ]
  ),
  (
    'cable-internal-rotation',
    'Cable Internal Rotation',
    'Omuz',
    array['Göğüs'],
    'Kablo',
    'strength',
    'Dirseği gövde yanında sabit tutup ön kolu kablo direncine karşı içe döndürün.',
    'beginner',
    array[
      'Kabloyu dirsek hizasına ayarla ve çalışan kolun istasyona yakın olacak şekilde yan dur.',
      'Dirseğini doksan derece büküp gövdene sabitleyerek tutacağı kavra.',
      'Üst kolunu oynatmadan ön kolunu kontrollü biçimde karnına doğru döndür.',
      'Kablo gerilimini koruyarak başlangıç pozisyonuna dön.'
    ]
  ),
  (
    'band-pull-apart',
    'Band Pull Apart',
    'Omuz',
    array['Sırt'],
    'Direnç Bandı',
    'strength',
    'Direnç bandını göğüs hizasında iki yana açarak arka omuz ve üst sırtı çalıştırın.',
    'beginner',
    array[
      'Bandı omuz genişliğinde tutup kollarını göğüs hizasında öne uzat.',
      'Dirseklerini hafif kırık tutarak bandı iki yana doğru aç.',
      'Kürek kemiklerini yaklaştırıp bandı kontrollü biçimde başlangıca getir.'
    ]
  ),
  (
    'hip-abduction-machine',
    'Hip Abduction Machine',
    'Glute',
    array['Kalça'],
    'Makine',
    'strength',
    'Makinede dizleri kontrollü biçimde dışa açarak kalça kaslarını çalıştırın.',
    'beginner',
    array[
      'Makineye oturup sırtını desteğe yasla ve pedleri dizlerinin dışına ayarla.',
      'Gövdeni sabit tutarak dizlerini kontrollü biçimde dışa aç.',
      'Kalça gerilimini koruyarak bacaklarını yavaşça başlangıca getir.'
    ]
  ),
  (
    'hip-adduction-machine',
    'Hip Adduction Machine',
    'Kalça',
    array[]::text[],
    'Makine',
    'strength',
    'Makinede bacakları kontrollü biçimde içe kapatarak kalça addüktörlerini çalıştırın.',
    'beginner',
    array[
      'Makineye oturup sırtını desteğe yasla ve pedleri dizlerinin içine ayarla.',
      'Gövdeni sabit tutarak bacaklarını kontrollü biçimde birbirine yaklaştır.',
      'Gerilimi koruyarak bacaklarını yavaşça başlangıç açıklığına getir.'
    ]
  ),
  (
    'cossack-squat',
    'Cossack Squat',
    'Quadriceps',
    array['Glute', 'Hamstring', 'Kalça'],
    'Vücut Ağırlığı',
    'strength',
    'Geniş duruşta bir dizi büküp diğer bacağı uzatarak yana kontrollü çömelin.',
    'intermediate',
    array[
      'Ayaklarını geniş açıp parmaklarını hafifçe dışa çevir.',
      'Ağırlığını bir tarafa aktararak o dizini bük ve diğer bacağını uzat.',
      'Göğsünü açık ve çalışan ayağını yerde tutarak kontrollü biçimde alçal.',
      'Bükülü bacağınla zemini itip merkeze dön ve taraf değiştir.'
    ]
  ),
  (
    'tibialis-raise',
    'Tibialis Raise',
    'Baldır',
    array[]::text[],
    'Vücut Ağırlığı',
    'strength',
    'Topukları yerde tutup ayak parmaklarını yukarı çekerek kaval önünü çalıştırın.',
    'beginner',
    array[
      'Sırtını duvara dayayıp ayaklarını biraz öne yerleştir.',
      'Topuklarını yerde tutarak ayak parmaklarını mümkün olduğunca yukarı kaldır.',
      'Kontrolü koruyarak ayaklarını tekrar zemine indir.'
    ]
  ),
  (
    'donkey-calf-raise',
    'Donkey Calf Raise',
    'Baldır',
    array[]::text[],
    'Vücut Ağırlığı',
    'strength',
    'Kalçadan öne eğik pozisyonda topukları tam hareket açıklığında kaldırıp indirin.',
    'beginner',
    array[
      'Sabit bir yüzeyden destek alıp kalçadan öne doğru eğil.',
      'Topuklarını kontrollü biçimde aşağı indirerek baldırlarını ger.',
      'Ayak parmaklarından güç alıp topuklarını mümkün olduğunca yükselt.'
    ]
  ),
  (
    'spider-curl',
    'Spider Curl',
    'Biceps',
    array['Ön Kol'],
    'Dumbbell',
    'strength',
    'Eğimli sehpada yüzüstü pozisyonda kolları sabit tutarak dumbbell curl yapın.',
    'intermediate',
    array[
      'Eğimli sehpaya yüzüstü uzanıp dumbbellları kolların açık halde aşağı sarkıt.',
      'Üst kollarını sabit tutarak dumbbellları omuzlarına doğru kaldır.',
      'Biceps gerilimini koruyarak ağırlıkları kontrollü biçimde indir.'
    ]
  ),
  (
    'bayesian-cable-curl',
    'Bayesian Cable Curl',
    'Biceps',
    array['Ön Kol'],
    'Kablo',
    'strength',
    'Kablo arkadan gelirken kolu gövdenin gerisinde tutarak kontrollü curl yapın.',
    'intermediate',
    array[
      'Alt kablo tutacağını tek elle kavrayıp istasyondan öne doğru adım at.',
      'Çalışan kolunu gövdenin biraz gerisinde ve dirseğini sabit tut.',
      'Tutacağı omzuna doğru kaldırıp bicepsini sık.',
      'Kablo gerilimini koruyarak kolunu kontrollü biçimde geriye uzat.'
    ]
  ),
  (
    '90-90-hip-switch',
    '90/90 Hip Switch',
    'Kalça',
    array['Glute'],
    'Vücut Ağırlığı',
    'mobility',
    'Oturur pozisyonda iki dizi kontrollü biçimde yana çevirerek kalça rotasyonunu çalıştırın.',
    'intermediate',
    array[
      'Oturup dizlerini bükerek ayaklarını omuz genişliğinden biraz açık yerleştir.',
      'İki dizini birlikte bir yana indirip bacaklarında doksan derecelik açılar oluştur.',
      'Gövdeni mümkün olduğunca dik tutarak dizlerini kontrollü biçimde merkeze getir.',
      'Aynı hareketi diğer tarafa doğru tekrarla.'
    ]
  ),
  (
    'couch-stretch',
    'Couch Stretch',
    'Kalça',
    array['Quadriceps'],
    'Vücut Ağırlığı',
    'mobility',
    'Arka ayağı yükseltiye dayayıp yarım diz çökerek ön kalça ve quadriceps bölgesini esnetin.',
    'beginner',
    array[
      'Bir dizini duvar veya sehpa yakınına koyup ayağını arkadaki yüzeye dayandır.',
      'Diğer ayağını öne alarak dengeli bir yarım diz çöküş pozisyonu kur.',
      'Kalçanı hafifçe öne alıp gövdeni dik tutarak esnemeyi koru.'
    ]
  ),
  (
    'shoulder-pass-through',
    'Shoulder Pass Through',
    'Omuz',
    array['Sırt'],
    'Direnç Bandı',
    'mobility',
    'Direnç bandını geniş tutuşla önden arkaya geçirerek omuz hareket açıklığını kontrollü çalıştırın.',
    'beginner',
    array[
      'Bandı iki elinle geniş tutuşta kavrayıp kollarını öne uzat.',
      'Dirseklerini açık tutarak bandı başının üzerinden kontrollü biçimde arkaya geçir.',
      'Omuzlarını zorlamadan aynı yolu izleyerek bandı tekrar öne getir.'
    ]
  ),
  (
    'sled-push',
    'Sled Push',
    'Full Body',
    array['Quadriceps', 'Glute', 'Omuz'],
    'Ağırlık Kızağı',
    'cardio',
    'Ağırlık kızağını güçlü ve düzenli adımlarla ileri iterek tüm vücudu çalıştırın.',
    'intermediate',
    array[
      'Kızak tutacaklarını kavrayıp gövdeni öne eğerek karnını sık.',
      'Kollarını sabit tutup kısa ve güçlü adımlarla kızağı ileri it.',
      'Dizlerini ayak yönünde tutarak seçilen mesafe boyunca düzenli tempoyu koru.'
    ]
  );

create temporary table exercise_catalog_baseline on commit drop as
select *
from public.exercises;

do $$
declare
  controlled_groups constant text[] := array[
    'Göğüs',
    'Sırt',
    'Omuz',
    'Biceps',
    'Triceps',
    'Ön Kol',
    'Quadriceps',
    'Hamstring',
    'Glute',
    'Baldır',
    'Karın',
    'Kalça',
    'Bel',
    'Full Body'
  ];
begin
  if (select count(*) from phase_7_1c_exercise_seed) <> 18 then
    raise exception 'Phase 7.1C exercise seed must contain exactly 18 rows.';
  end if;

  if exists (
    select 1
    from phase_7_1c_exercise_seed seed
    join public.exercises exercise
      on lower(exercise.name) = lower(seed.name)
     and exercise.slug <> seed.slug
  ) then
    raise exception 'Phase 7.1C exercise seed conflicts with an existing exercise name.';
  end if;

  if exists (
    select 1
    from phase_7_1c_exercise_seed
    where primary_muscle_group <> all(controlled_groups)
       or difficulty not in ('beginner', 'intermediate', 'advanced')
       or exercise_type not in ('strength', 'cardio', 'mobility')
       or cardinality(instructions) < 3
       or cardinality(instructions) > 4
       or primary_muscle_group = any(secondary_muscle_groups)
  ) then
    raise exception 'Phase 7.1C exercise seed contains invalid metadata.';
  end if;

  if exists (
    select 1
    from phase_7_1c_exercise_seed seed
    cross join lateral unnest(seed.secondary_muscle_groups) muscle_group
    where muscle_group <> all(controlled_groups)
  ) then
    raise exception 'Phase 7.1C exercise seed contains an invalid secondary muscle group.';
  end if;

  if exists (
    select 1
    from phase_7_1c_exercise_seed seed
    cross join lateral unnest(seed.instructions) instruction
    where btrim(instruction) = ''
  ) then
    raise exception 'Phase 7.1C exercise seed contains an empty instruction.';
  end if;
end
$$;

insert into public.exercises (
  slug,
  name,
  primary_muscle_group,
  secondary_muscle_groups,
  equipment,
  exercise_type,
  description,
  difficulty,
  instructions
)
select
  slug,
  name,
  primary_muscle_group,
  secondary_muscle_groups,
  equipment,
  exercise_type,
  description,
  difficulty,
  instructions
from phase_7_1c_exercise_seed
on conflict (slug) do nothing;

do $$
begin
  if exists (
    select 1
    from phase_7_1c_exercise_seed seed
    left join public.exercises exercise using (slug)
    where exercise.id is null
       or exercise.name is distinct from seed.name
       or exercise.primary_muscle_group is distinct from seed.primary_muscle_group
       or exercise.secondary_muscle_groups is distinct from seed.secondary_muscle_groups
       or exercise.equipment is distinct from seed.equipment
       or exercise.exercise_type is distinct from seed.exercise_type
       or exercise.description is distinct from seed.description
       or exercise.difficulty is distinct from seed.difficulty
       or exercise.instructions is distinct from seed.instructions
       or exercise.is_active is not true
  ) then
    raise exception 'Phase 7.1C exercise seed verification failed.';
  end if;

  if exists (
    select * from exercise_catalog_baseline
    except
    select exercise.*
    from public.exercises exercise
    join exercise_catalog_baseline baseline using (id)
  ) or exists (
    select exercise.*
    from public.exercises exercise
    join exercise_catalog_baseline baseline using (id)
    except
    select * from exercise_catalog_baseline
  ) then
    raise exception 'Phase 7.1C seed changed an existing exercise.';
  end if;
end
$$;

commit;
