begin;

insert into public.exercises (
  name,
  slug,
  primary_muscle_group,
  secondary_muscle_groups,
  equipment,
  exercise_type,
  description
)
values
  ('Barbell Squat', 'barbell-squat', 'Bacak', array['Kalça', 'Core'], 'Barbell', 'strength', 'Barbell omuzlarda sabitken kalçayı geriye ve aşağı indirip kontrollü biçimde ayağa kalkın.'),
  ('Goblet Squat', 'goblet-squat', 'Bacak', array['Kalça', 'Core'], 'Dumbbell', 'strength', 'Ağırlığı göğüs önünde tutarak dik gövdeyle squat yapın.'),
  ('Leg Press', 'leg-press', 'Bacak', array['Kalça'], 'Makine', 'strength', 'Ayakları platforma yerleştirip dizleri kilitlemeden platformu itin.'),
  ('Romanian Deadlift', 'romanian-deadlift', 'Arka Bacak', array['Kalça', 'Sırt'], 'Barbell', 'strength', 'Dizleri hafif kırıp kalçadan menteşe yaparak barı bacaklara yakın indirin.'),
  ('Conventional Deadlift', 'conventional-deadlift', 'Arka Zincir', array['Sırt', 'Kalça', 'Core'], 'Barbell', 'strength', 'Barı yerden nötr omurga ve güçlü kalça sürüşüyle kaldırın.'),
  ('Hip Thrust', 'hip-thrust', 'Kalça', array['Arka Bacak'], 'Barbell', 'strength', 'Üst sırtı sehpaya dayayıp kalçayı tam ekstansiyona kaldırın.'),
  ('Walking Lunge', 'walking-lunge', 'Bacak', array['Kalça', 'Core'], 'Dumbbell', 'strength', 'Öne uzun bir adım atıp arka dizi kontrollü biçimde zemine yaklaştırın.'),
  ('Bulgarian Split Squat', 'bulgarian-split-squat', 'Bacak', array['Kalça', 'Core'], 'Dumbbell', 'strength', 'Arka ayağı yükseltiye alıp öndeki bacakla kontrollü çömelin.'),
  ('Leg Extension', 'leg-extension', 'Ön Bacak', array[]::text[], 'Makine', 'strength', 'Dizleri kontrollü açarak quadriceps kaslarını sıkın.'),
  ('Lying Leg Curl', 'lying-leg-curl', 'Arka Bacak', array['Baldır'], 'Makine', 'strength', 'Topukları kalçaya doğru çekip ağırlığı kontrollü indirin.'),
  ('Standing Calf Raise', 'standing-calf-raise', 'Baldır', array[]::text[], 'Makine', 'strength', 'Topukları tam hareket açıklığında yükseltip indirin.'),
  ('Seated Calf Raise', 'seated-calf-raise', 'Baldır', array[]::text[], 'Makine', 'strength', 'Dizler bükülüyken topukları yükselterek baldırı çalıştırın.'),
  ('Bench Press', 'bench-press', 'Göğüs', array['Arka Kol', 'Omuz'], 'Barbell', 'strength', 'Barı göğse kontrollü indirip omuzları sabit tutarak yukarı itin.'),
  ('Incline Dumbbell Press', 'incline-dumbbell-press', 'Göğüs', array['Omuz', 'Arka Kol'], 'Dumbbell', 'strength', 'Eğimli sehpada dumbbellları üst göğüs hizasından yukarı itin.'),
  ('Dumbbell Fly', 'dumbbell-fly', 'Göğüs', array['Omuz'], 'Dumbbell', 'strength', 'Dirsekleri hafif kırık tutup kolları yay çizerek açıp kapatın.'),
  ('Push Up', 'push-up', 'Göğüs', array['Arka Kol', 'Omuz', 'Core'], 'Vücut Ağırlığı', 'strength', 'Vücudu düz çizgide tutarak göğsü zemine yaklaştırıp itin.'),
  ('Cable Crossover', 'cable-crossover', 'Göğüs', array['Omuz'], 'Kablo', 'strength', 'Kablo kollarını göğüs önünde kontrollü biçimde birleştirin.'),
  ('Overhead Press', 'overhead-press', 'Omuz', array['Arka Kol', 'Core'], 'Barbell', 'strength', 'Barı baş üstüne doğru dikey hatta itin ve beli aşırı kavislendirmeyin.'),
  ('Dumbbell Shoulder Press', 'dumbbell-shoulder-press', 'Omuz', array['Arka Kol'], 'Dumbbell', 'strength', 'Dumbbellları omuz hizasından baş üstüne itin.'),
  ('Lateral Raise', 'lateral-raise', 'Omuz', array[]::text[], 'Dumbbell', 'strength', 'Kolları hafif kırık tutup ağırlıkları omuz hizasına kaldırın.'),
  ('Rear Delt Fly', 'rear-delt-fly', 'Arka Omuz', array['Üst Sırt'], 'Dumbbell', 'strength', 'Gövde öne eğikken kolları yana açarak kürek kemiklerini yaklaştırın.'),
  ('Face Pull', 'face-pull', 'Arka Omuz', array['Üst Sırt'], 'Kablo', 'strength', 'İpi yüz hizasına çekip dirsekleri dışarıda tutun.'),
  ('Pull Up', 'pull-up', 'Sırt', array['Ön Kol', 'Core'], 'Barfiks Demiri', 'strength', 'Kürek kemiklerini aşağı çekerek göğsü bara yaklaştırın.'),
  ('Lat Pulldown', 'lat-pulldown', 'Sırt', array['Ön Kol'], 'Kablo', 'strength', 'Barı göğüs üstüne çekerken omuzları kulaklardan uzak tutun.'),
  ('Barbell Row', 'barbell-row', 'Sırt', array['Ön Kol', 'Arka Omuz'], 'Barbell', 'strength', 'Kalçadan eğilip barı karın bölgesine doğru çekin.'),
  ('Seated Cable Row', 'seated-cable-row', 'Sırt', array['Ön Kol', 'Arka Omuz'], 'Kablo', 'strength', 'Gövdeyi sabit tutup tutacağı karına çekin.'),
  ('One Arm Dumbbell Row', 'one-arm-dumbbell-row', 'Sırt', array['Ön Kol'], 'Dumbbell', 'strength', 'Destek alarak dumbbellı kalçaya doğru çekin.'),
  ('Chest Supported Row', 'chest-supported-row', 'Sırt', array['Arka Omuz', 'Ön Kol'], 'Dumbbell', 'strength', 'Göğsü eğimli sehpaya dayayıp ağırlıkları geriye çekin.'),
  ('Straight Arm Pulldown', 'straight-arm-pulldown', 'Sırt', array['Core'], 'Kablo', 'strength', 'Kolları düz tutup barı kalçalara doğru indirin.'),
  ('Barbell Curl', 'barbell-curl', 'Ön Kol', array['Önkol'], 'Barbell', 'strength', 'Dirsekleri gövde yanında sabit tutup barı kaldırın.'),
  ('Dumbbell Curl', 'dumbbell-curl', 'Ön Kol', array['Önkol'], 'Dumbbell', 'strength', 'Dumbbellları kontrollü biçimde omuzlara doğru kaldırın.'),
  ('Hammer Curl', 'hammer-curl', 'Ön Kol', array['Önkol'], 'Dumbbell', 'strength', 'Avuç içleri birbirine bakarken dumbbellları kaldırın.'),
  ('Cable Curl', 'cable-curl', 'Ön Kol', array['Önkol'], 'Kablo', 'strength', 'Kablo direncini koruyarak dirsekleri bükün.'),
  ('Triceps Pushdown', 'triceps-pushdown', 'Arka Kol', array[]::text[], 'Kablo', 'strength', 'Dirsekleri gövde yanında tutup kabloyu aşağı itin.'),
  ('Overhead Triceps Extension', 'overhead-triceps-extension', 'Arka Kol', array['Omuz'], 'Dumbbell', 'strength', 'Ağırlığı baş arkasından yukarı uzatırken dirsekleri sabit tutun.'),
  ('Skull Crusher', 'skull-crusher', 'Arka Kol', array[]::text[], 'EZ Bar', 'strength', 'Üst kolları sabit tutup barı alın hizasına indirip kaldırın.'),
  ('Close Grip Bench Press', 'close-grip-bench-press', 'Arka Kol', array['Göğüs', 'Omuz'], 'Barbell', 'strength', 'Dar tutuşla barı kontrollü indirip dirsekleri gövdeye yakın tutun.'),
  ('Plank', 'plank', 'Core', array['Omuz'], 'Vücut Ağırlığı', 'strength', 'Dirsekler üzerinde vücudu düz çizgide sabit tutun.'),
  ('Side Plank', 'side-plank', 'Core', array['Omuz', 'Kalça'], 'Vücut Ağırlığı', 'strength', 'Yan pozisyonda kalçayı kaldırıp gövdeyi düz tutun.'),
  ('Crunch', 'crunch', 'Core', array[]::text[], 'Vücut Ağırlığı', 'strength', 'Bel zeminde kalırken kürek kemiklerini kontrollü kaldırın.'),
  ('Reverse Crunch', 'reverse-crunch', 'Core', array[]::text[], 'Vücut Ağırlığı', 'strength', 'Dizleri göğse çekip kalçayı zeminden hafifçe kaldırın.'),
  ('Hanging Knee Raise', 'hanging-knee-raise', 'Core', array['Önkol'], 'Barfiks Demiri', 'strength', 'Asılı pozisyonda dizleri göğse doğru kontrollü kaldırın.'),
  ('Russian Twist', 'russian-twist', 'Core', array[]::text[], 'Vücut Ağırlığı', 'strength', 'Gövdeyi hafif geriye alıp kontrollü biçimde iki yana döndürün.'),
  ('Bird Dog', 'bird-dog', 'Core', array['Kalça', 'Sırt'], 'Vücut Ağırlığı', 'mobility', 'Dört ayak pozisyonunda karşı kol ve bacağı uzatıp gövdeyi sabit tutun.'),
  ('Dead Bug', 'dead-bug', 'Core', array['Kalça'], 'Vücut Ağırlığı', 'mobility', 'Bel boşluğunu koruyarak karşı kol ve bacağı kontrollü uzatın.'),
  ('Treadmill Walk', 'treadmill-walk', 'Kardiyo', array['Bacak'], 'Koşu Bandı', 'cardio', 'Hızı ve eğimi seviyenize göre ayarlayarak tempolu yürüyün.'),
  ('Treadmill Run', 'treadmill-run', 'Kardiyo', array['Bacak'], 'Koşu Bandı', 'cardio', 'Kontrollü bir tempoda koşun ve süre ile mesafeyi takip edin.'),
  ('Stationary Bike', 'stationary-bike', 'Kardiyo', array['Bacak'], 'Sabit Bisiklet', 'cardio', 'Sele yüksekliğini ayarlayıp sürdürülebilir dirençte pedal çevirin.'),
  ('Elliptical', 'elliptical', 'Kardiyo', array['Bacak', 'Kol'], 'Eliptik', 'cardio', 'Dengeli ritimde tüm vücudu kullanarak çalışın.'),
  ('Rowing Machine', 'rowing-machine', 'Kardiyo', array['Sırt', 'Bacak', 'Kol'], 'Kürek Ergometresi', 'cardio', 'Bacak sürüşüyle başlayıp gövde ve kol çekişiyle hareketi tamamlayın.'),
  ('Jump Rope', 'jump-rope', 'Kardiyo', array['Baldır', 'Omuz'], 'Atlama İpi', 'cardio', 'Küçük ve ritmik sıçrayışlarla ipi kontrollü çevirin.'),
  ('Stair Climber', 'stair-climber', 'Kardiyo', array['Bacak', 'Kalça'], 'Merdiven Makinesi', 'cardio', 'Gövdeyi dik tutup sabit tempoda basamak çıkın.'),
  ('Burpee', 'burpee', 'Tüm Vücut', array['Göğüs', 'Bacak', 'Core'], 'Vücut Ağırlığı', 'cardio', 'Squat, plank ve sıçrama bölümlerini akıcı biçimde birleştirin.'),
  ('Mountain Climber', 'mountain-climber', 'Core', array['Omuz', 'Bacak'], 'Vücut Ağırlığı', 'cardio', 'Plank pozisyonunda dizleri sırayla göğse çekin.'),
  ('Kettlebell Swing', 'kettlebell-swing', 'Kalça', array['Arka Bacak', 'Core'], 'Kettlebell', 'strength', 'Kalça menteşesiyle kettlebellı öne savurun; hareketi kollarla çekmeyin.'),
  ('Glute Bridge', 'glute-bridge', 'Kalça', array['Arka Bacak'], 'Vücut Ağırlığı', 'strength', 'Sırt üstü pozisyonda kalçayı sıkıp yukarı kaldırın.'),
  ('Good Morning', 'good-morning', 'Arka Bacak', array['Kalça', 'Sırt'], 'Barbell', 'strength', 'Bar omuzlardayken kalçadan menteşe yapıp gövdeyi öne eğin.'),
  ('Assisted Pull Up', 'assisted-pull-up', 'Sırt', array['Ön Kol'], 'Makine', 'strength', 'Destek miktarını ayarlayıp kontrollü bir barfiks yapın.'),
  ('Assisted Dip', 'assisted-dip', 'Arka Kol', array['Göğüs', 'Omuz'], 'Makine', 'strength', 'Destekle birlikte dirsekleri büküp gövdeyi kontrollü indirip itin.'),
  ('Bodyweight Squat', 'bodyweight-squat', 'Bacak', array['Kalça', 'Core'], 'Vücut Ağırlığı', 'strength', 'Ağırlıksız squat yaparken dizleri ayak yönünde takip ettirin.')
on conflict (slug) do update
set
  name = excluded.name,
  primary_muscle_group = excluded.primary_muscle_group,
  secondary_muscle_groups = excluded.secondary_muscle_groups,
  equipment = excluded.equipment,
  exercise_type = excluded.exercise_type,
  description = excluded.description,
  is_active = true,
  updated_at = now();

insert into public.program_templates (
  title,
  slug,
  description,
  goal,
  level,
  days_per_week,
  equipment_requirements
)
values
  ('Yeni Başlayan Full Body', 'beginner-full-body', 'Temel hareket kalıplarını öğreten dengeli üç günlük başlangıç programı.', 'general_fitness', 'beginner', 3, array['Dumbbell', 'Makine', 'Kablo']),
  ('Kas Gelişimi Push Pull Legs', 'muscle-gain-ppl', 'Kas gruplarını itiş, çekiş ve bacak günlerine ayıran üç günlük program.', 'muscle_gain', 'intermediate', 3, array['Barbell', 'Dumbbell', 'Kablo', 'Makine']),
  ('Yağ Kaybı Başlangıç', 'weight-loss-starter', 'Kuvvet egzersizleri ile ölçülü kardiyoyu birleştiren başlangıç programı.', 'weight_loss', 'beginner', 3, array['Dumbbell', 'Kablo', 'Kardiyo Makinesi']),
  ('Temel Güç', 'strength-foundation', 'Squat, bench press ve deadlift çevresinde ilerleyen üç günlük güç programı.', 'strength_gain', 'intermediate', 3, array['Barbell', 'Dumbbell', 'Kablo'])
on conflict (slug) do update
set
  title = excluded.title,
  description = excluded.description,
  goal = excluded.goal,
  level = excluded.level,
  days_per_week = excluded.days_per_week,
  equipment_requirements = excluded.equipment_requirements,
  is_active = true,
  updated_at = now();

with seed(program_slug, day_number, title, description) as (
  values
    ('beginner-full-body', 1, 'Gün 1', 'Squat, itiş ve çekiş temelleri.'),
    ('beginner-full-body', 2, 'Gün 2', 'Makine destekli tüm vücut çalışması.'),
    ('beginner-full-body', 3, 'Gün 3', 'Tek taraflı hareketler ve düşük yoğunluklu kardiyo.'),
    ('muscle-gain-ppl', 1, 'Gün 1 - İtiş', 'Göğüs, omuz ve arka kol odaklı gün.'),
    ('muscle-gain-ppl', 2, 'Gün 2 - Çekiş', 'Sırt ve ön kol odaklı gün.'),
    ('muscle-gain-ppl', 3, 'Gün 3 - Bacak', 'Ön bacak, arka bacak, kalça ve baldır odaklı gün.'),
    ('weight-loss-starter', 1, 'Gün 1', 'Tüm vücut kuvvet ve tempolu yürüyüş.'),
    ('weight-loss-starter', 2, 'Gün 2', 'Düşük darbeli kardiyo ve core.'),
    ('weight-loss-starter', 3, 'Gün 3', 'Tüm vücut devre ve kondisyon.'),
    ('strength-foundation', 1, 'Gün 1 - Squat', 'Squat ve alt vücut kuvveti.'),
    ('strength-foundation', 2, 'Gün 2 - Bench Press', 'Bench press ve üst vücut itiş kuvveti.'),
    ('strength-foundation', 3, 'Gün 3 - Deadlift', 'Deadlift ve arka zincir kuvveti.')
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
    ('beginner-full-body', 1, 1, 'goblet-squat', 3, 10, 12, null, null, 90),
    ('beginner-full-body', 1, 2, 'bench-press', 3, 8, 10, null, null, 90),
    ('beginner-full-body', 1, 3, 'lat-pulldown', 3, 10, 12, null, null, 75),
    ('beginner-full-body', 1, 4, 'romanian-deadlift', 3, 10, 12, null, null, 90),
    ('beginner-full-body', 1, 5, 'plank', 3, null, null, 30, null, 45),
    ('beginner-full-body', 1, 6, 'treadmill-walk', 1, null, null, 600, null, 0),
    ('beginner-full-body', 2, 1, 'leg-press', 3, 10, 12, null, null, 90),
    ('beginner-full-body', 2, 2, 'dumbbell-shoulder-press', 3, 10, 12, null, null, 75),
    ('beginner-full-body', 2, 3, 'seated-cable-row', 3, 10, 12, null, null, 75),
    ('beginner-full-body', 2, 4, 'hip-thrust', 3, 10, 12, null, null, 90),
    ('beginner-full-body', 2, 5, 'dead-bug', 3, 8, 10, null, null, 45),
    ('beginner-full-body', 2, 6, 'stationary-bike', 1, null, null, 600, null, 0),
    ('beginner-full-body', 3, 1, 'bodyweight-squat', 3, 12, 15, null, null, 60),
    ('beginner-full-body', 3, 2, 'incline-dumbbell-press', 3, 10, 12, null, null, 75),
    ('beginner-full-body', 3, 3, 'assisted-pull-up', 3, 6, 10, null, null, 90),
    ('beginner-full-body', 3, 4, 'walking-lunge', 3, 10, 12, null, null, 75),
    ('beginner-full-body', 3, 5, 'side-plank', 3, null, null, 25, null, 45),
    ('beginner-full-body', 3, 6, 'elliptical', 1, null, null, 600, null, 0),
    ('muscle-gain-ppl', 1, 1, 'bench-press', 4, 6, 8, null, null, 120),
    ('muscle-gain-ppl', 1, 2, 'incline-dumbbell-press', 3, 8, 12, null, null, 90),
    ('muscle-gain-ppl', 1, 3, 'overhead-press', 3, 6, 10, null, null, 120),
    ('muscle-gain-ppl', 1, 4, 'lateral-raise', 3, 12, 15, null, null, 60),
    ('muscle-gain-ppl', 1, 5, 'triceps-pushdown', 3, 10, 15, null, null, 60),
    ('muscle-gain-ppl', 1, 6, 'overhead-triceps-extension', 3, 10, 12, null, null, 60),
    ('muscle-gain-ppl', 2, 1, 'conventional-deadlift', 3, 4, 6, null, null, 180),
    ('muscle-gain-ppl', 2, 2, 'pull-up', 3, 6, 10, null, null, 120),
    ('muscle-gain-ppl', 2, 3, 'barbell-row', 3, 8, 10, null, null, 120),
    ('muscle-gain-ppl', 2, 4, 'face-pull', 3, 12, 15, null, null, 60),
    ('muscle-gain-ppl', 2, 5, 'barbell-curl', 3, 8, 12, null, null, 75),
    ('muscle-gain-ppl', 2, 6, 'hammer-curl', 3, 10, 12, null, null, 60),
    ('muscle-gain-ppl', 3, 1, 'barbell-squat', 4, 6, 8, null, null, 150),
    ('muscle-gain-ppl', 3, 2, 'romanian-deadlift', 3, 8, 10, null, null, 120),
    ('muscle-gain-ppl', 3, 3, 'leg-press', 3, 10, 12, null, null, 90),
    ('muscle-gain-ppl', 3, 4, 'lying-leg-curl', 3, 10, 15, null, null, 75),
    ('muscle-gain-ppl', 3, 5, 'leg-extension', 3, 10, 15, null, null, 75),
    ('muscle-gain-ppl', 3, 6, 'standing-calf-raise', 4, 12, 15, null, null, 60),
    ('weight-loss-starter', 1, 1, 'goblet-squat', 3, 12, 15, null, null, 60),
    ('weight-loss-starter', 1, 2, 'push-up', 3, 8, 15, null, null, 60),
    ('weight-loss-starter', 1, 3, 'seated-cable-row', 3, 10, 12, null, null, 60),
    ('weight-loss-starter', 1, 4, 'glute-bridge', 3, 12, 15, null, null, 60),
    ('weight-loss-starter', 1, 5, 'mountain-climber', 3, null, null, 30, null, 30),
    ('weight-loss-starter', 1, 6, 'treadmill-walk', 1, null, null, 900, null, 0),
    ('weight-loss-starter', 2, 1, 'stationary-bike', 1, null, null, 1200, null, 0),
    ('weight-loss-starter', 2, 2, 'bird-dog', 3, 8, 10, null, null, 30),
    ('weight-loss-starter', 2, 3, 'dead-bug', 3, 8, 10, null, null, 30),
    ('weight-loss-starter', 2, 4, 'side-plank', 3, null, null, 25, null, 30),
    ('weight-loss-starter', 2, 5, 'bodyweight-squat', 3, 15, 20, null, null, 45),
    ('weight-loss-starter', 2, 6, 'jump-rope', 5, null, null, 60, null, 30),
    ('weight-loss-starter', 3, 1, 'walking-lunge', 3, 10, 12, null, null, 60),
    ('weight-loss-starter', 3, 2, 'dumbbell-shoulder-press', 3, 10, 12, null, null, 60),
    ('weight-loss-starter', 3, 3, 'lat-pulldown', 3, 10, 12, null, null, 60),
    ('weight-loss-starter', 3, 4, 'kettlebell-swing', 4, 12, 15, null, null, 45),
    ('weight-loss-starter', 3, 5, 'burpee', 3, 6, 10, null, null, 45),
    ('weight-loss-starter', 3, 6, 'elliptical', 1, null, null, 900, null, 0),
    ('strength-foundation', 1, 1, 'barbell-squat', 5, 3, 5, null, null, 180),
    ('strength-foundation', 1, 2, 'romanian-deadlift', 3, 6, 8, null, null, 150),
    ('strength-foundation', 1, 3, 'walking-lunge', 3, 8, 10, null, null, 90),
    ('strength-foundation', 1, 4, 'lying-leg-curl', 3, 8, 12, null, null, 75),
    ('strength-foundation', 1, 5, 'standing-calf-raise', 3, 10, 15, null, null, 60),
    ('strength-foundation', 1, 6, 'plank', 3, null, null, 45, null, 45),
    ('strength-foundation', 2, 1, 'bench-press', 5, 3, 5, null, null, 180),
    ('strength-foundation', 2, 2, 'overhead-press', 3, 5, 8, null, null, 150),
    ('strength-foundation', 2, 3, 'barbell-row', 4, 6, 8, null, null, 120),
    ('strength-foundation', 2, 4, 'close-grip-bench-press', 3, 6, 8, null, null, 120),
    ('strength-foundation', 2, 5, 'face-pull', 3, 12, 15, null, null, 60),
    ('strength-foundation', 2, 6, 'dead-bug', 3, 8, 10, null, null, 45),
    ('strength-foundation', 3, 1, 'conventional-deadlift', 5, 2, 4, null, null, 210),
    ('strength-foundation', 3, 2, 'leg-press', 3, 5, 8, null, null, 150),
    ('strength-foundation', 3, 3, 'pull-up', 4, 5, 8, null, null, 120),
    ('strength-foundation', 3, 4, 'hip-thrust', 3, 6, 10, null, null, 120),
    ('strength-foundation', 3, 5, 'hammer-curl', 3, 8, 12, null, null, 60),
    ('strength-foundation', 3, 6, 'side-plank', 3, null, null, 30, null, 45)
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

insert into public.meal_types (name, slug, sort_order, is_default)
values
  ('Kahvaltı', 'breakfast', 1, true),
  ('Öğle', 'lunch', 2, true),
  ('Akşam', 'dinner', 3, true),
  ('Ara Öğün', 'snack', 4, true)
on conflict (slug) do update
set
  name = excluded.name,
  sort_order = excluded.sort_order,
  is_default = true,
  is_active = true,
  updated_at = now();

insert into public.foods (
  name,
  slug,
  source,
  serving_quantity,
  serving_unit,
  calories,
  protein_g,
  carbohydrate_g,
  fat_g
)
values
  ('Tavuk Göğsü, Pişmiş', 'cooked-chicken-breast', 'public', 100, 'g', 165, 31.0, 0.0, 3.6),
  ('Yumurta', 'egg', 'public', 1, 'adet', 72, 6.3, 0.4, 4.8),
  ('Beyaz Pirinç, Pişmiş', 'cooked-white-rice', 'public', 100, 'g', 130, 2.7, 28.2, 0.3),
  ('Makarna, Pişmiş', 'cooked-pasta', 'public', 100, 'g', 157, 5.8, 30.9, 0.9),
  ('Yoğurt, Sade', 'plain-yogurt', 'public', 100, 'g', 61, 3.5, 4.7, 3.3),
  ('Süt, Yarım Yağlı', 'semi-skimmed-milk', 'public', 100, 'ml', 47, 3.4, 4.9, 1.5),
  ('Yulaf Ezmesi', 'rolled-oats', 'public', 100, 'g', 389, 16.9, 66.3, 6.9),
  ('Muz', 'banana', 'public', 1, 'adet', 105, 1.3, 27.0, 0.4),
  ('Elma', 'apple', 'public', 1, 'adet', 95, 0.5, 25.0, 0.3),
  ('Tam Buğday Ekmeği', 'whole-wheat-bread', 'public', 1, 'dilim', 69, 3.6, 11.6, 1.1),
  ('Beyaz Ekmek', 'white-bread', 'public', 1, 'dilim', 75, 2.6, 14.0, 1.0),
  ('Ton Balığı, Suda', 'tuna-in-water', 'public', 100, 'g', 116, 25.5, 0.0, 0.8),
  ('Somon, Pişmiş', 'cooked-salmon', 'public', 100, 'g', 206, 22.0, 0.0, 12.0),
  ('Yağsız Dana Eti, Pişmiş', 'cooked-lean-beef', 'public', 100, 'g', 217, 26.1, 0.0, 11.8),
  ('Yeşil Mercimek, Pişmiş', 'cooked-green-lentils', 'public', 100, 'g', 116, 9.0, 20.1, 0.4),
  ('Nohut, Pişmiş', 'cooked-chickpeas', 'public', 100, 'g', 164, 8.9, 27.4, 2.6),
  ('Kuru Fasulye, Pişmiş', 'cooked-kidney-beans', 'public', 100, 'g', 127, 8.7, 22.8, 0.5),
  ('Patates, Haşlanmış', 'boiled-potato', 'public', 100, 'g', 87, 1.9, 20.1, 0.1),
  ('Tatlı Patates, Pişmiş', 'cooked-sweet-potato', 'public', 100, 'g', 90, 2.0, 20.7, 0.2),
  ('Brokoli, Pişmiş', 'cooked-broccoli', 'public', 100, 'g', 35, 2.4, 7.2, 0.4),
  ('Ispanak, Pişmiş', 'cooked-spinach', 'public', 100, 'g', 23, 3.0, 3.8, 0.3),
  ('Domates', 'tomato', 'public', 100, 'g', 18, 0.9, 3.9, 0.2),
  ('Salatalık', 'cucumber', 'public', 100, 'g', 15, 0.7, 3.6, 0.1),
  ('Zeytinyağı', 'olive-oil', 'public', 10, 'ml', 88, 0.0, 0.0, 10.0),
  ('Badem', 'almonds', 'public', 30, 'g', 174, 6.4, 6.5, 15.0),
  ('Ceviz', 'walnuts', 'public', 30, 'g', 196, 4.6, 4.1, 19.6),
  ('Fıstık Ezmesi', 'peanut-butter', 'public', 30, 'g', 188, 7.5, 6.0, 16.0),
  ('Lor Peyniri', 'curd-cheese', 'public', 100, 'g', 98, 11.1, 3.4, 4.3),
  ('Beyaz Peynir', 'feta-cheese', 'public', 100, 'g', 264, 14.2, 4.1, 21.3),
  ('Avokado', 'avocado', 'public', 100, 'g', 160, 2.0, 8.5, 14.7)
on conflict (slug) do update
set
  name = excluded.name,
  source = 'public',
  serving_quantity = excluded.serving_quantity,
  serving_unit = excluded.serving_unit,
  calories = excluded.calories,
  protein_g = excluded.protein_g,
  carbohydrate_g = excluded.carbohydrate_g,
  fat_g = excluded.fat_g,
  is_active = true,
  updated_at = now();

commit;
