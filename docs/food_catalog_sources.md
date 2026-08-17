# Phase 7.2B Food Catalog Sources

All nutrient values come from USDA FoodData Central. SR Legacy values are the
published values per 100 g. FNDDS liquid values are normalized to 100 ml using
the source portion weight of 30.5 g per US fluid ounce (29.5735295625 ml), then
rounded to two decimal places to match the `foods` schema.

| Slug | Turkish name | Source | FDC ID | Source URL | Serving | kcal | Protein (g) | Carbohydrate (g) | Fat (g) | Notes |
|---|---|---|---:|---|---:|---:|---:|---:|---:|---|
| turkey-breast | Hindi Göğsü | USDA FDC SR Legacy | 171496 | https://fdc.nal.usda.gov/fdc-app.html#/food/171496/food-details | 100 g | 147 | 30.13 | 0 | 2.08 | Roasted, meat only |
| chicken-thigh | Tavuk Butu | USDA FDC SR Legacy | 172388 | https://fdc.nal.usda.gov/fdc-app.html#/food/172388/food-details | 100 g | 179 | 24.76 | 0 | 8.15 | Roasted, meat only |
| lean-ground-beef-90 | %90 Yağsız Dana Kıyma | USDA FDC SR Legacy | 171794 | https://fdc.nal.usda.gov/fdc-app.html#/food/171794/food-details | 100 g | 230 | 28.45 | 0 | 12.04 | Cooked, pan-browned crumbles |
| egg-white | Yumurta Beyazı | USDA FDC SR Legacy | 172183 | https://fdc.nal.usda.gov/fdc-app.html#/food/172183/food-details | 100 g | 52 | 10.90 | 0.73 | 0.17 | Raw, fresh |
| trout | Alabalık | USDA FDC SR Legacy | 172004 | https://fdc.nal.usda.gov/fdc-app.html#/food/172004/food-details | 100 g | 190 | 26.63 | 0 | 8.47 | Mixed species, cooked dry heat |
| sea-bass | Levrek | USDA FDC SR Legacy | 173694 | https://fdc.nal.usda.gov/fdc-app.html#/food/173694/food-details | 100 g | 124 | 23.63 | 0 | 2.56 | Mixed species, cooked dry heat |
| shrimp | Karides | USDA FDC SR Legacy | 175180 | https://fdc.nal.usda.gov/fdc-app.html#/food/175180/food-details | 100 g | 99 | 23.98 | 0.20 | 0.28 | Cooked |
| canned-sardines | Konserve Sardalya | USDA FDC SR Legacy | 175139 | https://fdc.nal.usda.gov/fdc-app.html#/food/175139/food-details | 100 g | 208 | 24.62 | 0 | 11.45 | Atlantic, canned in oil, drained, with bone |
| tuna-in-oil-drained | Yağda Ton Balığı, Süzülmüş | USDA FDC SR Legacy | 173708 | https://fdc.nal.usda.gov/fdc-app.html#/food/173708/food-details | 100 g | 198 | 29.13 | 0 | 8.21 | Light tuna, canned in oil, drained |
| plain-kefir | Kefir | USDA FDC FNDDS 2021-2023 | 2705394 | https://fdc.nal.usda.gov/fdc-app.html#/food/2705394/food-details | 100 ml | 53.63 | 3.70 | 7.71 | 0.99 | Converted from per-100-g values using 30.5 g/fl oz |
| low-fat-milk | Az Yağlı Süt | USDA FDC FNDDS 2021-2023 | 2705387 | https://fdc.nal.usda.gov/fdc-app.html#/food/2705387/food-details | 100 ml | 44.35 | 3.49 | 5.34 | 0.98 | 1% milk; converted using 30.5 g/fl oz |
| whole-milk | Tam Yağlı Süt | USDA FDC FNDDS 2021-2023 | 2705385 | https://fdc.nal.usda.gov/fdc-app.html#/food/2705385/food-details | 100 ml | 62.91 | 3.37 | 4.78 | 3.30 | Converted using 30.5 g/fl oz |
| cottage-cheese | Cottage Peyniri | USDA FDC SR Legacy | 172179 | https://fdc.nal.usda.gov/fdc-app.html#/food/172179/food-details | 100 g | 98 | 11.12 | 3.38 | 4.30 | Creamed, large or small curd |
| cooked-black-eyed-peas | Börülce, Pişmiş | USDA FDC SR Legacy | 173759 | https://fdc.nal.usda.gov/fdc-app.html#/food/173759/food-details | 100 g | 116 | 7.73 | 20.76 | 0.53 | Mature seeds, boiled without salt |
| cooked-bulgur | Bulgur, Pişmiş | USDA FDC SR Legacy | 170287 | https://fdc.nal.usda.gov/fdc-app.html#/food/170287/food-details | 100 g | 83 | 3.08 | 18.58 | 0.24 | Cooked |
| cooked-brown-rice | Esmer Pirinç, Pişmiş | USDA FDC SR Legacy | 169704 | https://fdc.nal.usda.gov/fdc-app.html#/food/169704/food-details | 100 g | 123 | 2.74 | 25.58 | 0.97 | Long-grain, cooked |
| cooked-whole-wheat-pasta | Tam Buğday Makarna, Pişmiş | USDA FDC SR Legacy | 168910 | https://fdc.nal.usda.gov/fdc-app.html#/food/168910/food-details | 100 g | 149 | 5.99 | 30.07 | 1.71 | Whole-wheat, cooked |
| cooked-couscous | Kuskus, Pişmiş | USDA FDC SR Legacy | 169700 | https://fdc.nal.usda.gov/fdc-app.html#/food/169700/food-details | 100 g | 112 | 3.79 | 23.22 | 0.16 | Cooked |
| boiled-corn | Mısır, Haşlanmış | USDA FDC SR Legacy | 169999 | https://fdc.nal.usda.gov/fdc-app.html#/food/169999/food-details | 100 g | 96 | 3.41 | 20.98 | 1.50 | Sweet yellow corn, boiled without salt |
| rye-bread | Çavdar Ekmeği | USDA FDC SR Legacy | 172684 | https://fdc.nal.usda.gov/fdc-app.html#/food/172684/food-details | 100 g | 259 | 8.50 | 48.30 | 3.30 | Rye bread |
| cooked-quinoa | Kinoa, Pişmiş | USDA FDC SR Legacy | 168917 | https://fdc.nal.usda.gov/fdc-app.html#/food/168917/food-details | 100 g | 120 | 4.40 | 21.30 | 1.92 | Cooked |
| cooked-barley | Arpa, Pişmiş | USDA FDC SR Legacy | 170285 | https://fdc.nal.usda.gov/fdc-app.html#/food/170285/food-details | 100 g | 123 | 2.26 | 28.22 | 0.44 | Pearled, cooked |
| rice-cake | Pirinç Patlağı | USDA FDC SR Legacy | 170250 | https://fdc.nal.usda.gov/fdc-app.html#/food/170250/food-details | 100 g | 387 | 8.20 | 81.50 | 2.80 | Brown rice, plain, unsalted |
| hazelnuts | Fındık | USDA FDC SR Legacy | 170581 | https://fdc.nal.usda.gov/fdc-app.html#/food/170581/food-details | 100 g | 628 | 14.95 | 16.70 | 60.75 | Raw generic hazelnuts/filberts |
| pistachios | Antep Fıstığı | USDA FDC SR Legacy | 170184 | https://fdc.nal.usda.gov/fdc-app.html#/food/170184/food-details | 100 g | 560 | 20.16 | 27.17 | 45.32 | Raw |
| tahini | Tahin | USDA FDC SR Legacy | 170189 | https://fdc.nal.usda.gov/fdc-app.html#/food/170189/food-details | 100 g | 595 | 17.00 | 21.19 | 53.76 | Roasted/toasted kernels |
| pumpkin-seeds | Kabak Çekirdeği | USDA FDC SR Legacy | 170556 | https://fdc.nal.usda.gov/fdc-app.html#/food/170556/food-details | 100 g | 559 | 30.23 | 10.71 | 49.05 | Dried kernels |
| sunflower-seeds | Ay Çekirdeği | USDA FDC SR Legacy | 170562 | https://fdc.nal.usda.gov/fdc-app.html#/food/170562/food-details | 100 g | 584 | 20.78 | 20.00 | 51.46 | Dried kernels |
| flaxseeds | Keten Tohumu | USDA FDC SR Legacy | 169414 | https://fdc.nal.usda.gov/fdc-app.html#/food/169414/food-details | 100 g | 534 | 18.29 | 28.88 | 42.16 | Whole seed |
| chia-seeds | Chia Tohumu | USDA FDC SR Legacy | 170554 | https://fdc.nal.usda.gov/fdc-app.html#/food/170554/food-details | 100 g | 486 | 16.54 | 42.12 | 30.74 | Dried seed |
| orange | Portakal | USDA FDC SR Legacy | 169097 | https://fdc.nal.usda.gov/fdc-app.html#/food/169097/food-details | 100 g | 47 | 0.94 | 11.75 | 0.12 | Raw, all commercial varieties |
| strawberries | Çilek | USDA FDC SR Legacy | 167762 | https://fdc.nal.usda.gov/fdc-app.html#/food/167762/food-details | 100 g | 32 | 0.67 | 7.68 | 0.30 | Raw |
| pear | Armut | USDA FDC SR Legacy | 169118 | https://fdc.nal.usda.gov/fdc-app.html#/food/169118/food-details | 100 g | 57 | 0.36 | 15.23 | 0.14 | Raw |
| grapes | Üzüm | USDA FDC SR Legacy | 174683 | https://fdc.nal.usda.gov/fdc-app.html#/food/174683/food-details | 100 g | 69 | 0.72 | 18.10 | 0.16 | Red or green, raw |
| peach | Şeftali | USDA FDC SR Legacy | 169928 | https://fdc.nal.usda.gov/fdc-app.html#/food/169928/food-details | 100 g | 39 | 0.91 | 9.54 | 0.25 | Yellow, raw |
| kiwi | Kivi | USDA FDC SR Legacy | 168153 | https://fdc.nal.usda.gov/fdc-app.html#/food/168153/food-details | 100 g | 61 | 1.14 | 14.66 | 0.52 | Green, raw |
| watermelon | Karpuz | USDA FDC SR Legacy | 167765 | https://fdc.nal.usda.gov/fdc-app.html#/food/167765/food-details | 100 g | 30 | 0.61 | 7.55 | 0.15 | Raw |
| cherries | Kiraz | USDA FDC SR Legacy | 171719 | https://fdc.nal.usda.gov/fdc-app.html#/food/171719/food-details | 100 g | 63 | 1.06 | 16.01 | 0.20 | Sweet, raw |
| red-bell-pepper | Kırmızı Biber | USDA FDC SR Legacy | 170108 | https://fdc.nal.usda.gov/fdc-app.html#/food/170108/food-details | 100 g | 26 | 0.99 | 6.03 | 0.30 | Sweet red pepper, raw |
| carrot | Havuç | USDA FDC SR Legacy | 170393 | https://fdc.nal.usda.gov/fdc-app.html#/food/170393/food-details | 100 g | 41 | 0.93 | 9.58 | 0.24 | Raw |
| zucchini | Kabak | USDA FDC SR Legacy | 169291 | https://fdc.nal.usda.gov/fdc-app.html#/food/169291/food-details | 100 g | 17 | 1.21 | 3.11 | 0.32 | Includes skin, raw |
| cauliflower | Karnabahar | USDA FDC SR Legacy | 169986 | https://fdc.nal.usda.gov/fdc-app.html#/food/169986/food-details | 100 g | 25 | 1.92 | 4.97 | 0.28 | Raw |
| mushrooms | Mantar | USDA FDC SR Legacy | 169251 | https://fdc.nal.usda.gov/fdc-app.html#/food/169251/food-details | 100 g | 22 | 3.09 | 3.26 | 0.34 | White mushrooms, raw |
| onion | Soğan | USDA FDC SR Legacy | 170000 | https://fdc.nal.usda.gov/fdc-app.html#/food/170000/food-details | 100 g | 40 | 1.10 | 9.34 | 0.10 | Raw |
| cooked-green-beans | Taze Fasulye, Pişmiş | USDA FDC SR Legacy | 169141 | https://fdc.nal.usda.gov/fdc-app.html#/food/169141/food-details | 100 g | 35 | 1.89 | 7.88 | 0.28 | Boiled, drained, without salt |
| cooked-green-peas | Bezelye, Pişmiş | USDA FDC SR Legacy | 170420 | https://fdc.nal.usda.gov/fdc-app.html#/food/170420/food-details | 100 g | 84 | 5.36 | 15.63 | 0.22 | Boiled, drained, without salt |
| white-cabbage | Beyaz Lahana | USDA FDC SR Legacy | 169975 | https://fdc.nal.usda.gov/fdc-app.html#/food/169975/food-details | 100 g | 25 | 1.28 | 5.80 | 0.10 | Common cabbage, raw |
