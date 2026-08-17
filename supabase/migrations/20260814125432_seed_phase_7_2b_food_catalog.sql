do $$
declare
  v_total integer;
  v_active_public integer;
  v_private integer;
  v_target integer;
begin
  select
    count(*),
    count(*) filter (where source = 'public' and is_active),
    count(*) filter (where source in ('custom', 'ai')),
    count(*) filter (where slug = any (array[
      'turkey-breast', 'chicken-thigh', 'lean-ground-beef-90',
      'egg-white', 'trout', 'sea-bass', 'shrimp', 'canned-sardines',
      'tuna-in-oil-drained', 'plain-kefir', 'low-fat-milk', 'whole-milk',
      'cottage-cheese', 'cooked-black-eyed-peas', 'cooked-bulgur',
      'cooked-brown-rice', 'cooked-whole-wheat-pasta', 'cooked-couscous',
      'boiled-corn', 'rye-bread', 'cooked-quinoa', 'cooked-barley',
      'rice-cake', 'hazelnuts', 'pistachios', 'tahini', 'pumpkin-seeds',
      'sunflower-seeds', 'flaxseeds', 'chia-seeds', 'orange',
      'strawberries', 'pear', 'grapes', 'peach', 'kiwi', 'watermelon',
      'cherries', 'red-bell-pepper', 'carrot', 'zucchini', 'cauliflower',
      'mushrooms', 'onion', 'cooked-green-beans', 'cooked-green-peas',
      'white-cabbage'
    ]::text[]))
  into v_total, v_active_public, v_private, v_target
  from public.foods;

  if not (
    (v_total = 30 and v_active_public = 30 and v_private = 0 and v_target = 0)
    or
    (v_total = 77 and v_active_public = 77 and v_private = 0 and v_target = 47)
  ) then
    raise exception 'Phase 7.2B requires the verified initial or final catalog state';
  end if;
end
$$;

insert into public.foods (
  user_id,
  name,
  slug,
  brand,
  source,
  serving_quantity,
  serving_unit,
  calories,
  protein_g,
  carbohydrate_g,
  fat_g,
  is_active
)
values
  (null, 'Hindi Göğsü', 'turkey-breast', null, 'public', 100, 'g', 147, 30.13, 0, 2.08, true),
  (null, 'Tavuk Butu', 'chicken-thigh', null, 'public', 100, 'g', 179, 24.76, 0, 8.15, true),
  (null, '%90 Yağsız Dana Kıyma', 'lean-ground-beef-90', null, 'public', 100, 'g', 230, 28.45, 0, 12.04, true),
  (null, 'Yumurta Beyazı', 'egg-white', null, 'public', 100, 'g', 52, 10.90, 0.73, 0.17, true),
  (null, 'Alabalık', 'trout', null, 'public', 100, 'g', 190, 26.63, 0, 8.47, true),
  (null, 'Levrek', 'sea-bass', null, 'public', 100, 'g', 124, 23.63, 0, 2.56, true),
  (null, 'Karides', 'shrimp', null, 'public', 100, 'g', 99, 23.98, 0.20, 0.28, true),
  (null, 'Konserve Sardalya', 'canned-sardines', null, 'public', 100, 'g', 208, 24.62, 0, 11.45, true),
  (null, 'Yağda Ton Balığı, Süzülmüş', 'tuna-in-oil-drained', null, 'public', 100, 'g', 198, 29.13, 0, 8.21, true),
  (null, 'Kefir', 'plain-kefir', null, 'public', 100, 'ml', 53.63, 3.70, 7.71, 0.99, true),
  (null, 'Az Yağlı Süt', 'low-fat-milk', null, 'public', 100, 'ml', 44.35, 3.49, 5.34, 0.98, true),
  (null, 'Tam Yağlı Süt', 'whole-milk', null, 'public', 100, 'ml', 62.91, 3.37, 4.78, 3.30, true),
  (null, 'Cottage Peyniri', 'cottage-cheese', null, 'public', 100, 'g', 98, 11.12, 3.38, 4.30, true),
  (null, 'Börülce, Pişmiş', 'cooked-black-eyed-peas', null, 'public', 100, 'g', 116, 7.73, 20.76, 0.53, true),
  (null, 'Bulgur, Pişmiş', 'cooked-bulgur', null, 'public', 100, 'g', 83, 3.08, 18.58, 0.24, true),
  (null, 'Esmer Pirinç, Pişmiş', 'cooked-brown-rice', null, 'public', 100, 'g', 123, 2.74, 25.58, 0.97, true),
  (null, 'Tam Buğday Makarna, Pişmiş', 'cooked-whole-wheat-pasta', null, 'public', 100, 'g', 149, 5.99, 30.07, 1.71, true),
  (null, 'Kuskus, Pişmiş', 'cooked-couscous', null, 'public', 100, 'g', 112, 3.79, 23.22, 0.16, true),
  (null, 'Mısır, Haşlanmış', 'boiled-corn', null, 'public', 100, 'g', 96, 3.41, 20.98, 1.50, true),
  (null, 'Çavdar Ekmeği', 'rye-bread', null, 'public', 100, 'g', 259, 8.50, 48.30, 3.30, true),
  (null, 'Kinoa, Pişmiş', 'cooked-quinoa', null, 'public', 100, 'g', 120, 4.40, 21.30, 1.92, true),
  (null, 'Arpa, Pişmiş', 'cooked-barley', null, 'public', 100, 'g', 123, 2.26, 28.22, 0.44, true),
  (null, 'Pirinç Patlağı', 'rice-cake', null, 'public', 100, 'g', 387, 8.20, 81.50, 2.80, true),
  (null, 'Fındık', 'hazelnuts', null, 'public', 100, 'g', 628, 14.95, 16.70, 60.75, true),
  (null, 'Antep Fıstığı', 'pistachios', null, 'public', 100, 'g', 560, 20.16, 27.17, 45.32, true),
  (null, 'Tahin', 'tahini', null, 'public', 100, 'g', 595, 17.00, 21.19, 53.76, true),
  (null, 'Kabak Çekirdeği', 'pumpkin-seeds', null, 'public', 100, 'g', 559, 30.23, 10.71, 49.05, true),
  (null, 'Ay Çekirdeği', 'sunflower-seeds', null, 'public', 100, 'g', 584, 20.78, 20.00, 51.46, true),
  (null, 'Keten Tohumu', 'flaxseeds', null, 'public', 100, 'g', 534, 18.29, 28.88, 42.16, true),
  (null, 'Chia Tohumu', 'chia-seeds', null, 'public', 100, 'g', 486, 16.54, 42.12, 30.74, true),
  (null, 'Portakal', 'orange', null, 'public', 100, 'g', 47, 0.94, 11.75, 0.12, true),
  (null, 'Çilek', 'strawberries', null, 'public', 100, 'g', 32, 0.67, 7.68, 0.30, true),
  (null, 'Armut', 'pear', null, 'public', 100, 'g', 57, 0.36, 15.23, 0.14, true),
  (null, 'Üzüm', 'grapes', null, 'public', 100, 'g', 69, 0.72, 18.10, 0.16, true),
  (null, 'Şeftali', 'peach', null, 'public', 100, 'g', 39, 0.91, 9.54, 0.25, true),
  (null, 'Kivi', 'kiwi', null, 'public', 100, 'g', 61, 1.14, 14.66, 0.52, true),
  (null, 'Karpuz', 'watermelon', null, 'public', 100, 'g', 30, 0.61, 7.55, 0.15, true),
  (null, 'Kiraz', 'cherries', null, 'public', 100, 'g', 63, 1.06, 16.01, 0.20, true),
  (null, 'Kırmızı Biber', 'red-bell-pepper', null, 'public', 100, 'g', 26, 0.99, 6.03, 0.30, true),
  (null, 'Havuç', 'carrot', null, 'public', 100, 'g', 41, 0.93, 9.58, 0.24, true),
  (null, 'Kabak', 'zucchini', null, 'public', 100, 'g', 17, 1.21, 3.11, 0.32, true),
  (null, 'Karnabahar', 'cauliflower', null, 'public', 100, 'g', 25, 1.92, 4.97, 0.28, true),
  (null, 'Mantar', 'mushrooms', null, 'public', 100, 'g', 22, 3.09, 3.26, 0.34, true),
  (null, 'Soğan', 'onion', null, 'public', 100, 'g', 40, 1.10, 9.34, 0.10, true),
  (null, 'Taze Fasulye, Pişmiş', 'cooked-green-beans', null, 'public', 100, 'g', 35, 1.89, 7.88, 0.28, true),
  (null, 'Bezelye, Pişmiş', 'cooked-green-peas', null, 'public', 100, 'g', 84, 5.36, 15.63, 0.22, true),
  (null, 'Beyaz Lahana', 'white-cabbage', null, 'public', 100, 'g', 25, 1.28, 5.80, 0.10, true)
on conflict (slug) do nothing;
