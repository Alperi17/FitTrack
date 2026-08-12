begin;

update public.exercises
set
  secondary_muscle_groups = array_replace(
    secondary_muscle_groups,
    'Önkol',
    'Ön Kol'
  ),
  updated_at = now()
where secondary_muscle_groups @> array['Önkol'];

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
  ('Incline Barbell Press', 'incline-barbell-press', 'Göğüs', array['Omuz', 'Arka Kol'], 'Barbell', 'strength', 'Eğimli sehpada barı üst göğüs hizasına kontrollü indirip yukarı itin.'),
  ('Decline Bench Press', 'decline-bench-press', 'Göğüs', array['Arka Kol', 'Omuz'], 'Barbell', 'strength', 'Decline sehpada barı alt göğüs hizasına indirip kontrollü biçimde itin.'),
  ('Machine Chest Press', 'machine-chest-press', 'Göğüs', array['Arka Kol', 'Omuz'], 'Makine', 'strength', 'Makine koltuğunu ayarlayıp tutacakları göğüs hizasından öne doğru itin.'),
  ('Pec Deck Fly', 'pec-deck-fly', 'Göğüs', array['Omuz'], 'Makine', 'strength', 'Dirsekleri pedlerde sabit tutarak kolları göğüs önünde kontrollü biçimde birleştirin.'),
  ('Dumbbell Pullover', 'dumbbell-pullover', 'Göğüs', array['Sırt', 'Arka Kol'], 'Dumbbell', 'strength', 'Dumbbellı iki elle tutup baş arkasına kontrollü indirin ve göğüs üzerine geri getirin.'),
  ('T Bar Row', 't-bar-row', 'Sırt', array['Ön Kol', 'Arka Omuz'], 'T Bar', 'strength', 'Göğsü açık tutup tutacağı karın bölgesine çekerek kürek kemiklerini yaklaştırın.'),
  ('Machine Seated Row', 'machine-seated-row', 'Sırt', array['Ön Kol', 'Arka Omuz'], 'Makine', 'strength', 'Göğsü desteğe dayayıp makine tutacaklarını gövdeye doğru çekin.'),
  ('Wide Grip Lat Pulldown', 'wide-grip-lat-pulldown', 'Sırt', array['Ön Kol'], 'Kablo', 'strength', 'Geniş tutuşla barı üst göğse çekerken omuzları aşağıda tutun.'),
  ('Neutral Grip Pulldown', 'neutral-grip-pulldown', 'Sırt', array['Ön Kol'], 'Kablo', 'strength', 'Nötr tutuşlu aparatı göğse doğru çekip kontrollü biçimde yukarı bırakın.'),
  ('Inverted Row', 'inverted-row', 'Sırt', array['Ön Kol', 'Arka Omuz', 'Core'], 'Vücut Ağırlığı', 'strength', 'Sabit barın altında gövdeyi düz tutarak göğsü bara doğru çekin.'),
  ('Arnold Press', 'arnold-press', 'Omuz', array['Arka Kol'], 'Dumbbell', 'strength', 'Dumbbellları yüz önünden dışa çevirerek baş üstüne kontrollü biçimde itin.'),
  ('Cable Lateral Raise', 'cable-lateral-raise', 'Omuz', array[]::text[], 'Kablo', 'strength', 'Kabloyu vücudun yanından omuz hizasına kadar kontrollü kaldırın.'),
  ('Dumbbell Front Raise', 'dumbbell-front-raise', 'Omuz', array[]::text[], 'Dumbbell', 'strength', 'Dumbbellları dirsekler hafif kırıkken öne ve omuz hizasına kaldırın.'),
  ('Machine Shoulder Press', 'machine-shoulder-press', 'Omuz', array['Arka Kol'], 'Makine', 'strength', 'Koltuğu ayarlayıp tutacakları omuz hizasından baş üstüne itin.'),
  ('Cable Upright Row', 'cable-upright-row', 'Omuz', array['Üst Sırt'], 'Kablo', 'strength', 'Kablo barını gövdeye yakın tutarak dirsekleri yana ve yukarı kaldırın.'),
  ('Reverse Pec Deck', 'reverse-pec-deck', 'Arka Omuz', array['Üst Sırt'], 'Makine', 'strength', 'Göğsü desteğe dayayıp kolları geriye açarak arka omuzları sıkın.'),
  ('Cable Rear Delt Fly', 'cable-rear-delt-fly', 'Arka Omuz', array['Üst Sırt'], 'Kablo', 'strength', 'Çapraz kabloları kollar hafif kırıkken dışa doğru açın.'),
  ('Preacher Curl', 'preacher-curl', 'Ön Kol', array['Ön Kol'], 'EZ Bar', 'strength', 'Üst kolları preacher sehpasına sabitleyip barı kontrollü kaldırın.'),
  ('Incline Dumbbell Curl', 'incline-dumbbell-curl', 'Ön Kol', array['Ön Kol'], 'Dumbbell', 'strength', 'Eğimli sehpada kolları aşağı sarkıtıp dumbbellları omuzlara doğru kaldırın.'),
  ('Concentration Curl', 'concentration-curl', 'Ön Kol', array['Ön Kol'], 'Dumbbell', 'strength', 'Dirseği bacağın iç kısmına dayayıp dumbbellı kontrollü biçimde kaldırın.'),
  ('Reverse Curl', 'reverse-curl', 'Ön Kol', array['Ön Kol'], 'EZ Bar', 'strength', 'Avuç içleri aşağı bakacak şekilde barı dirsekleri sabit tutarak kaldırın.'),
  ('Bench Dip', 'bench-dip', 'Arka Kol', array['Göğüs', 'Omuz'], 'Vücut Ağırlığı', 'strength', 'Elleri sehpaya yerleştirip dirsekleri bükerek gövdeyi kontrollü indirip itin.'),
  ('Rope Overhead Triceps Extension', 'rope-overhead-triceps-extension', 'Arka Kol', array['Omuz'], 'Kablo', 'strength', 'İpi baş arkasından ileri uzatırken üst kolları sabit tutun.'),
  ('Single Arm Triceps Pushdown', 'single-arm-triceps-pushdown', 'Arka Kol', array[]::text[], 'Kablo', 'strength', 'Tek kol tutacağını dirseği gövde yanında sabit tutarak aşağı itin.'),
  ('Diamond Push Up', 'diamond-push-up', 'Arka Kol', array['Göğüs', 'Omuz', 'Core'], 'Vücut Ağırlığı', 'strength', 'Elleri göğüs altında yakın konumlandırıp gövdeyi düz tutarak şınav yapın.'),
  ('Front Squat', 'front-squat', 'Ön Bacak', array['Kalça', 'Core'], 'Barbell', 'strength', 'Barı omuzların önünde sabitleyip dik gövdeyle kontrollü squat yapın.'),
  ('Hack Squat', 'hack-squat', 'Ön Bacak', array['Kalça'], 'Makine', 'strength', 'Sırtı makine desteğinde tutup dizleri ayak yönünde bükerek çömelin.'),
  ('Dumbbell Step Up', 'dumbbell-step-up', 'Bacak', array['Kalça', 'Core'], 'Dumbbell', 'strength', 'Dumbbellları yanlarda tutup yükseltiye tek ayakla kontrollü çıkın.'),
  ('Reverse Lunge', 'reverse-lunge', 'Bacak', array['Kalça', 'Core'], 'Dumbbell', 'strength', 'Bir ayağı geriye alıp iki dizi kontrollü bükerek başlangıç pozisyonuna dönün.'),
  ('Seated Leg Curl', 'seated-leg-curl', 'Arka Bacak', array['Baldır'], 'Makine', 'strength', 'Kalçayı koltukta sabit tutup topukları aşağı ve geriye doğru çekin.'),
  ('Nordic Hamstring Curl', 'nordic-hamstring-curl', 'Arka Bacak', array['Kalça'], 'Vücut Ağırlığı', 'strength', 'Ayak bilekleri sabitken gövdeyi dizlerden öne doğru yavaşça indirin.'),
  ('Single Leg Romanian Deadlift', 'single-leg-romanian-deadlift', 'Arka Bacak', array['Kalça', 'Core'], 'Dumbbell', 'strength', 'Tek ayak üzerinde kalçadan menteşe yapıp dumbbellı zemine doğru kontrollü indirin.'),
  ('Cable Glute Kickback', 'cable-glute-kickback', 'Kalça', array['Arka Bacak'], 'Kablo', 'strength', 'Ayak bileği aparatını geriye doğru itip kalçayı hareketin sonunda sıkın.'),
  ('Sumo Deadlift', 'sumo-deadlift', 'Kalça', array['Arka Bacak', 'Sırt', 'Core'], 'Barbell', 'strength', 'Geniş duruşta barı nötr omurgayla yerden kaldırıp kalçayı tam açın.'),
  ('Single Leg Calf Raise', 'single-leg-calf-raise', 'Baldır', array[]::text[], 'Vücut Ağırlığı', 'strength', 'Tek ayak üzerinde topuğu tam hareket açıklığında yükseltip indirin.'),
  ('Bicycle Crunch', 'bicycle-crunch', 'Core', array[]::text[], 'Vücut Ağırlığı', 'strength', 'Karşı dirsek ve dizi sırayla yaklaştırırken gövdeyi kontrollü döndürün.'),
  ('Hollow Body Hold', 'hollow-body-hold', 'Core', array[]::text[], 'Vücut Ağırlığı', 'strength', 'Bel zemine temas ederken kolları ve bacakları uzatıp pozisyonu koruyun.'),
  ('Pallof Press', 'pallof-press', 'Core', array['Omuz'], 'Kablo', 'strength', 'Kabloyu göğüs önünden ileri uzatırken gövdenin dönmesine direnin.'),
  ('Ab Wheel Rollout', 'ab-wheel-rollout', 'Core', array['Omuz', 'Sırt'], 'Ab Wheel', 'strength', 'Dizler üzerinde tekerleği öne yuvarlayıp beli çökertmeden geri çekin.'),
  ('Cable Crunch', 'cable-crunch', 'Core', array[]::text[], 'Kablo', 'strength', 'Dizler üzerinde kabloyu tutup kaburgaları kalçaya doğru kontrollü yaklaştırın.'),
  ('Air Bike', 'air-bike', 'Kardiyo', array['Bacak', 'Kol'], 'Air Bike', 'cardio', 'Kol ve bacakları birlikte kullanarak belirlenen süre veya mesafede pedal çevirin.'),
  ('Ski Erg', 'ski-erg', 'Kardiyo', array['Sırt', 'Arka Kol', 'Core'], 'SkiErg', 'cardio', 'Tutacakları baş üstünden aşağı çekerken kalça ve core kaslarını birlikte kullanın.'),
  ('Battle Rope Waves', 'battle-rope-waves', 'Kardiyo', array['Omuz', 'Core'], 'Savaş Halatı', 'cardio', 'Halatları dönüşümlü dalgalar halinde hareket ettirirken gövdeyi sabit tutun.'),
  ('Jumping Jack', 'jumping-jack', 'Kardiyo', array['Bacak', 'Omuz'], 'Vücut Ağırlığı', 'cardio', 'Ayakları yana açarken kolları baş üstüne kaldırıp ritmik biçimde başlangıca dönün.'),
  ('High Knees', 'high-knees', 'Kardiyo', array['Bacak', 'Core'], 'Vücut Ağırlığı', 'cardio', 'Dizleri sırayla kalça hizasına kaldırarak yerinde tempolu koşun.'),
  ('Cat Cow', 'cat-cow', 'Core', array['Sırt'], 'Vücut Ağırlığı', 'mobility', 'Dört ayak pozisyonunda omurgayı kontrollü biçimde yuvarlayıp çukurlaştırın.'),
  ('Worlds Greatest Stretch', 'worlds-greatest-stretch', 'Kalça', array['Arka Bacak', 'Sırt'], 'Vücut Ağırlığı', 'mobility', 'Uzun lunge pozisyonunda kalça, göğüs ve sırt rotasyonunu kontrollü uygulayın.'),
  ('Thoracic Rotation', 'thoracic-rotation', 'Sırt', array['Core', 'Omuz'], 'Vücut Ağırlığı', 'mobility', 'Dört ayak pozisyonunda bir kolu gövdenin altından geçirip tavana doğru açın.'),
  ('Hip Flexor Stretch', 'hip-flexor-stretch', 'Kalça', array['Ön Bacak'], 'Vücut Ağırlığı', 'mobility', 'Yarım diz çöküşte kalçayı hafifçe öne alarak ön kalça bölgesini esnetin.'),
  ('Ankle Dorsiflexion Mobilization', 'ankle-dorsiflexion-mobilization', 'Baldır', array['Ön Bacak'], 'Vücut Ağırlığı', 'mobility', 'Topuğu yerde tutup dizi ayak parmakları yönünde öne taşıyarak ayak bileğini mobilize edin.')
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

commit;
