begin;

create temporary table exercise_metadata_backfill (
  slug text primary key,
  difficulty text not null,
  instructions text[] not null
) on commit drop;

insert into exercise_metadata_backfill (slug, difficulty, instructions)
values
  ('ab-wheel-rollout', 'advanced', array['Dizlerinin üzerine geç ve tekerleği omuzlarının altında tut.', 'Karnını sıkıp tekerleği gövdeni düz tutarak öne yuvarla.', 'Belini çökertmeden karın gücüyle başlangıç pozisyonuna dön.']),
  ('air-bike', 'beginner', array['Sele yüksekliğini ayarla ve ayaklarını pedallara yerleştir.', 'Kolları itip çekerken bacaklarınla aynı anda pedal çevir.', 'Gövdeni dengede tutarak seçilen tempoyu süre boyunca koru.']),
  ('ankle-dorsiflexion-mobilization', 'beginner', array['Bir ayağını öne koy ve topuğunu tamamen yerde tut.', 'Dizini ayak parmakların yönünde kontrollü biçimde öne taşı.', 'Topuğu kaldırmadan başlangıca dön ve hareketi tekrarla.']),
  ('arnold-press', 'intermediate', array['Dumbbellları avuç içlerin yüzüne bakacak şekilde omuz önünde tut.', 'Ağırlıkları yukarı iterken avuçlarını kontrollü biçimde dışa çevir.', 'Dirseklerini büküp dönüşü tersine uygulayarak başlangıca dön.']),
  ('assisted-dip', 'beginner', array['Makinedeki desteği ayarla ve tutacaklarda dengeli pozisyon al.', 'Dirseklerini bükerek gövdeni kontrollü biçimde aşağı indir.', 'Dirseklerini açıp tricepslerini sıkarak başlangıca dön.']),
  ('assisted-pull-up', 'beginner', array['Makine desteğini ayarla ve barı omuz genişliğinden biraz geniş tut.', 'Omuzlarını aşağı çekip göğsünü bara doğru yükselt.', 'Kollarını kontrollü açarak başlangıç pozisyonuna dön.']),
  ('barbell-curl', 'beginner', array['Barı omuz genişliğinde al ve dirseklerini gövdene yakın tut.', 'Dirseklerini oynatmadan barı omuzlarına doğru kaldır.', 'Biceps gerilimini koruyarak barı kontrollü biçimde indir.']),
  ('barbell-row', 'intermediate', array['Barı tutup kalçadan eğil ve omurganı nötr konumda tut.', 'Dirseklerini geriye sürerek barı karın bölgesine çek.', 'Gövde açını bozmadan barı kontrollü biçimde aşağı indir.']),
  ('barbell-squat', 'intermediate', array['Barı üst sırtında sabitle ve ayaklarını dengeli yerleştir.', 'Karnını sıkıp kalçanı geriye ve aşağı doğru indir.', 'Dizlerini ayak yönünde tutarak zemini itip ayağa kalk.']),
  ('battle-rope-waves', 'intermediate', array['Halat uçlarını tutup dizlerini hafif bükerek dengeli dur.', 'Kollarını dönüşümlü kaldırıp indirerek düzenli dalgalar oluştur.', 'Gövdeni sabit tutup seçilen tempoyu süre boyunca koru.']),
  ('bench-dip', 'intermediate', array['Ellerini sehpa kenarına yerleştir ve kalçanı kenarın önüne al.', 'Dirseklerini geriye bükerek gövdeni kontrollü biçimde indir.', 'Omuzlarını yükseltmeden ellerinle itip başlangıca dön.']),
  ('bench-press', 'intermediate', array['Sehpaya uzan, ayaklarını yere bas ve barı dengeli tut.', 'Kürek kemiklerini sabit tutarak barı göğsüne kontrollü indir.', 'Ayaklarından destek alıp barı dikey hatta yukarı it.']),
  ('bicycle-crunch', 'beginner', array['Sırt üstü uzan ve ellerini başının yanlarına yerleştir.', 'Bir dizi göğse çekerken karşı omzunu dize doğru döndür.', 'Tarafları kontrollü biçimde değiştirerek belini yerde tut.']),
  ('bird-dog', 'beginner', array['Ellerin omuz, dizlerin kalça altında olacak şekilde dört ayak dur.', 'Karşı kol ve bacağını gövdenle aynı hizaya uzat.', 'Kalçanı döndürmeden kontrollü biçimde başlangıca dön ve taraf değiştir.']),
  ('bodyweight-squat', 'beginner', array['Ayaklarını omuz genişliğinde aç ve göğsünü dik tut.', 'Kalçanı geriye ve aşağı indirirken dizlerini ayak yönünde tut.', 'Topuklarından güç alarak kontrollü biçimde ayağa kalk.']),
  ('bulgarian-split-squat', 'intermediate', array['Arka ayağını yükseltiye koyup ön ayağında dengeni kur.', 'Ön dizini ayak yönünde bükerek kalçanı kontrollü indir.', 'Ön ayağınla zemini itip başlangıç pozisyonuna yüksel.']),
  ('burpee', 'intermediate', array['Ayakta başlayıp çömelerek ellerini zemine yerleştir.', 'Ayaklarını geriye alıp plank pozisyonuna geç ve tekrar öne getir.', 'Dikleşip kontrollü bir sıçramayla hareketi tamamla.']),
  ('cable-crossover', 'intermediate', array['Kablo kollarını tutup istasyonun ortasında dengeli dur.', 'Dirseklerini hafif kırık tutarak ellerini göğüs önünde birleştir.', 'Göğüs gerilimini koruyarak kollarını kontrollü biçimde aç.']),
  ('cable-crunch', 'beginner', array['Kablo ipini başının yanında tutarak dizlerinin üzerine geç.', 'Kalçanı sabit tutup kaburgalarını kalçana doğru yaklaştır.', 'Karın kontrolünü koruyarak gövdeni yavaşça başlangıca getir.']),
  ('cable-curl', 'beginner', array['Alt kablo aparatını tut ve dirseklerini gövdene sabitle.', 'Dirseklerini bükerek aparatı omuzlarına doğru çek.', 'Kablo gerilimini koruyarak kollarını kontrollü biçimde aç.']),
  ('cable-glute-kickback', 'beginner', array['Ayak bileği aparatını bağla ve makineden destek al.', 'Dizini hafif bükülü tutup bacağını kalçadan geriye uzat.', 'Belini oynatmadan bacağını kontrollü biçimde başlangıca getir.']),
  ('cable-lateral-raise', 'intermediate', array['Alt kabloyu dıştaki elinle tutup gövdeni sabitle.', 'Kolunu hafif kırık tutarak omuz hizasına kadar yana kaldır.', 'Kablo gerilimini koruyarak kolunu kontrollü biçimde indir.']),
  ('cable-rear-delt-fly', 'intermediate', array['Çapraz kabloları tutup kollarını göğüs önünde konumlandır.', 'Dirseklerini hafif kırık tutarak kollarını iki yana aç.', 'Omuz kontrolünü koruyarak ellerini yavaşça başlangıca getir.']),
  ('cable-upright-row', 'intermediate', array['Alt kablo barını omuz genişliğinden dar tut ve dik dur.', 'Dirseklerini yana yönlendirerek barı gövdene yakın biçimde kaldır.', 'Omuzlarını yükseltmeden barı kontrollü olarak aşağı indir.']),
  ('cat-cow', 'beginner', array['Ellerin omuz, dizlerin kalça altında olacak şekilde dört ayak dur.', 'Nefes verirken omurganı yukarı doğru yuvarla ve başını hafifçe indir.', 'Nefes alırken omurganı kontrollü çukurlaştırıp göğsünü öne aç.']),
  ('chest-supported-row', 'beginner', array['Eğimli sehpaya yüzüstü uzan ve dumbbellları aşağı sarkıt.', 'Dirseklerini geriye çekerek ağırlıkları gövdende yükselt.', 'Göğsünü sehpada tutup ağırlıkları kontrollü biçimde indir.']),
  ('close-grip-bench-press', 'intermediate', array['Sehpaya uzan ve barı omuz genişliğine yakın bir tutuşla al.', 'Dirseklerini gövdene yakın tutarak barı alt göğsüne indir.', 'Tricepslerini kullanıp barı kontrollü biçimde yukarı it.']),
  ('concentration-curl', 'beginner', array['Oturup dirseğini aynı taraftaki bacağının iç kısmına dayandır.', 'Üst kolunu sabit tutarak dumbbellı omzuna doğru kaldır.', 'Biceps gerilimini koruyarak ağırlığı yavaşça indir.']),
  ('conventional-deadlift', 'advanced', array['Barın orta ayağın üzerinde olacak şekilde dengeli bir duruş al.', 'Kalçadan eğilip barı tutarken omurganı nötr ve göğsünü açık tut.', 'Zemini itip kalçanı öne sürerek barla birlikte ayağa kalk.', 'Kalçanı geriye gönderip barı bacaklarına yakın biçimde yere indir.']),
  ('crunch', 'beginner', array['Sırt üstü uzan, dizlerini bük ve ayaklarını yere bas.', 'Belini yerde tutarak kürek kemiklerini kontrollü biçimde kaldır.', 'Karın gerilimini koruyarak omuzlarını yavaşça yere indir.']),
  ('dead-bug', 'beginner', array['Sırt üstü uzanıp kalça ve dizlerini doksan derece bük.', 'Belini yere bastırarak karşı kol ve bacağını yavaşça uzat.', 'Bel pozisyonunu bozmadan başlangıca dön ve taraf değiştir.']),
  ('decline-bench-press', 'intermediate', array['Decline sehpaya yerleşip ayaklarını sabitle ve barı dengeli tut.', 'Barı alt göğüs hizasına kontrollü biçimde indir.', 'Kürek kemiklerini sabit tutarak barı yukarı it.']),
  ('diamond-push-up', 'intermediate', array['Ellerini göğüs altında birbirine yakın yerleştirip plank pozisyonu al.', 'Gövdeni düz tutarak dirseklerini büküp göğsünü ellere yaklaştır.', 'Tricepslerini kullanarak zemini itip başlangıca dön.']),
  ('dumbbell-curl', 'beginner', array['Dumbbellları yanlarında tut ve dirseklerini gövdene sabitle.', 'Avuçlarını öne çevirip ağırlıkları omuzlarına doğru kaldır.', 'Üst kollarını oynatmadan dumbbellları kontrollü biçimde indir.']),
  ('dumbbell-fly', 'intermediate', array['Sehpaya uzanıp dumbbellları göğüs üzerinde karşılıklı tut.', 'Dirseklerini hafif kırık tutarak kollarını yay çizerek aç.', 'Göğsünü sıkarak ağırlıkları aynı yay üzerinde birleştir.']),
  ('dumbbell-front-raise', 'beginner', array['Dumbbellları uyluklarının önünde tutup dik dur.', 'Dirseklerini hafif kırık tutarak ağırlıkları omuz hizasına kaldır.', 'Gövdeni sallamadan dumbbellları kontrollü biçimde indir.']),
  ('dumbbell-pullover', 'intermediate', array['Sehpaya uzanıp tek dumbbellı iki elinle göğüs üzerinde tut.', 'Dirseklerini hafif kırık tutarak ağırlığı başının arkasına indir.', 'Kaburgalarını kontrol edip dumbbellı tekrar göğüs üzerine getir.']),
  ('dumbbell-shoulder-press', 'beginner', array['Dumbbellları omuz hizasında ve avuçların öne bakacak şekilde tut.', 'Gövdeni sabit tutarak ağırlıkları başının üzerine it.', 'Dirseklerini kontrollü bükerek dumbbellları omuz hizasına indir.']),
  ('dumbbell-step-up', 'intermediate', array['Dumbbellları yanlarında tutup sağlam yükseltinin önünde dur.', 'Bir ayağını yükseltiye tam basıp o bacakla yukarı çık.', 'Dengeni koruyarak kontrollü biçimde zemine geri in.']),
  ('elliptical', 'beginner', array['Pedallara çıkıp hareketli kolları dengeli biçimde tut.', 'Ayaklarınla pedal çevirirken kolları ritmik olarak itip çek.', 'Dik duruşu ve seçilen direnci süre boyunca koru.']),
  ('face-pull', 'beginner', array['İp aparatını yüz hizasına ayarla ve iki ucundan tut.', 'Dirseklerini dışarı açarak ipi yüzünün iki yanına çek.', 'Omuzlarını aşağıda tutup kollarını kontrollü biçimde uzat.']),
  ('front-squat', 'advanced', array['Barı omuzlarının önünde sabitle ve dirseklerini yüksek tut.', 'Dik gövdeyi koruyarak kalçanı aşağı indir.', 'Dizlerini ayak yönünde tutup zemini iterek ayağa kalk.']),
  ('glute-bridge', 'beginner', array['Sırt üstü uzan, dizlerini bük ve ayaklarını yere bas.', 'Topuklarından güç alıp kalçanı sıkarak yukarı kaldır.', 'Belini aşırı kavislendirmeden kalçanı kontrollü biçimde indir.']),
  ('goblet-squat', 'beginner', array['Dumbbellı göğüs önünde dik tutup ayaklarını dengeli yerleştir.', 'Göğsünü açık tutarak kalçanı geriye ve aşağı indir.', 'Topuklarından güç alıp kontrollü biçimde ayağa kalk.']),
  ('good-morning', 'advanced', array['Barı üst sırtında sabitle, dizlerini hafif bük ve karnını sık.', 'Kalçanı geriye göndererek nötr omurgayla gövdeni öne eğ.', 'Hamstring gerilimini koruyup kalçanı öne sürerek doğrul.']),
  ('hack-squat', 'beginner', array['Sırtını ve omuzlarını makine desteğine yerleştir.', 'Ayaklarını platforma basıp dizlerini ayak yönünde bükerek alçal.', 'Topuklarından güç alıp dizlerini kilitlemeden yukarı it.']),
  ('hammer-curl', 'beginner', array['Dumbbellları avuç içlerin birbirine bakacak şekilde yanlarında tut.', 'Dirseklerini sabit tutarak ağırlıkları omuzlarına doğru kaldır.', 'Nötr tutuşu koruyarak dumbbellları kontrollü biçimde indir.']),
  ('hanging-knee-raise', 'intermediate', array['Barı sağlam tutup kolların açık şekilde hareketsiz asıl.', 'Gövdeni sallamadan dizlerini göğsüne doğru kaldır.', 'Karın kontrolünü koruyarak bacaklarını yavaşça indir.']),
  ('high-knees', 'beginner', array['Ayaklarını kalça genişliğinde açıp dik dur.', 'Dizlerini sırayla kalça hizasına doğru tempolu kaldır.', 'Kollarını doğal biçimde kullanıp yumuşak adımlarla ritmi koru.']),
  ('hip-flexor-stretch', 'beginner', array['Bir dizin yerde, diğer ayağın önde olacak şekilde yarım diz çök.', 'Gövdeni dik tutup kalçanı hafifçe öne taşı.', 'Ön kalçada gerilim hissedilen konumu kontrollü biçimde koru.']),
  ('hip-thrust', 'intermediate', array['Üst sırtını sehpaya dayayıp barı kalça kıvrımında sabitle.', 'Ayaklarını yere basıp kalçanı yukarı doğru kaldır.', 'Üstte kalçanı sıkıp belini aşırı kavislendirmeden kontrollü in.']),
  ('hollow-body-hold', 'intermediate', array['Sırt üstü uzanıp belini zemine bastır.', 'Omuzlarını ve bacaklarını yerden kaldırarak vücudunu yay biçiminde tut.', 'Bel temasını kaybetmeden düzenli nefes alıp pozisyonu koru.']),
  ('incline-barbell-press', 'intermediate', array['Eğimli sehpaya yerleşip ayaklarını yere sabitle ve barı tut.', 'Barı üst göğüs hizasına kontrollü biçimde indir.', 'Omuzlarını sabit tutarak barı yukarı doğru it.']),
  ('incline-dumbbell-curl', 'intermediate', array['Eğimli sehpaya yaslanıp kollarını dumbbelllarla aşağı sarkıt.', 'Üst kollarını sabit tutarak ağırlıkları omuzlarına doğru kaldır.', 'Biceps gerilimini koruyarak dumbbellları tamamen kontrollü indir.']),
  ('incline-dumbbell-press', 'intermediate', array['Eğimli sehpaya yaslanıp dumbbellları üst göğüs hizasında tut.', 'Ağırlıkları dengeli biçimde yukarı ve hafifçe içeri it.', 'Omuz kontrolünü koruyarak dumbbellları yavaşça indir.']),
  ('inverted-row', 'intermediate', array['Sabit barın altına geçip barı tut ve vücudunu düz hizala.', 'Kürek kemiklerini geriye çekerek göğsünü bara yaklaştır.', 'Kalçanı düşürmeden kollarını kontrollü biçimde aç.']),
  ('jump-rope', 'intermediate', array['İp kollarını iki yanında tutup ipi ayaklarının arkasına yerleştir.', 'Bileklerinle ipi çevirirken küçük ve yumuşak sıçrayışlar yap.', 'Dik duruşu ve düzenli ritmi süre boyunca koru.']),
  ('jumping-jack', 'beginner', array['Ayakların bitişik ve kolların yanlarda olacak şekilde dik dur.', 'Sıçrayarak ayaklarını yana açarken kollarını baş üstüne kaldır.', 'Tekrar sıçrayıp ayaklarını ve kollarını başlangıca getir.']),
  ('kettlebell-swing', 'intermediate', array['Kettlebelli önünde tutup ayaklarını omuz genişliğinde aç.', 'Kalçanı geriye göndererek ağırlığı bacaklarının arasına yönlendir.', 'Kalçanı güçlü biçimde öne sürüp kettlebelli göğüs hizasına savur.', 'Kollarla çekmeden ağırlığın kontrollü biçimde geri dönmesine izin ver.']),
  ('lat-pulldown', 'beginner', array['Barı omuz genişliğinden biraz geniş tutup koltuğa yerleş.', 'Omuzlarını aşağı çekerek barı üst göğsüne doğru indir.', 'Gövdeni sabit tutup kollarını kontrollü biçimde uzat.']),
  ('lateral-raise', 'beginner', array['Dumbbellları yanlarında tutup dirseklerini hafifçe bük.', 'Gövdeni sallamadan ağırlıkları omuz hizasına kadar yana kaldır.', 'Omuz kontrolünü koruyarak dumbbellları yavaşça indir.']),
  ('leg-extension', 'beginner', array['Makineyi diz eklemin dönme noktasıyla hizalayarak otur.', 'Alt bacak pedini yukarı kaldırıp dizlerini kontrollü biçimde aç.', 'Quadriceps gerilimini koruyarak pedi yavaşça başlangıca indir.']),
  ('leg-press', 'beginner', array['Sırtını pede yasla ve ayaklarını platforma dengeli yerleştir.', 'Dizlerini göğsüne doğru kontrollü biçimde bük.', 'Belini pedde tutup platformu dizlerini kilitlemeden it.']),
  ('lying-leg-curl', 'beginner', array['Makineye yüzüstü uzanıp pedi ayak bileklerinin üstüne ayarla.', 'Kalçanı pedde tutarak topuklarını kalçana doğru çek.', 'Hamstring kontrolünü koruyarak ağırlığı yavaşça indir.']),
  ('machine-chest-press', 'beginner', array['Koltuğu tutacaklar göğüs hizasında olacak şekilde ayarla.', 'Sırtını pede dayayıp tutacakları öne doğru it.', 'Omuzlarını sabit tutarak dirseklerini kontrollü biçimde bük.']),
  ('machine-seated-row', 'beginner', array['Koltuğu ayarla ve göğsünü desteğe sabitleyerek tutacakları kavra.', 'Dirseklerini geriye sürüp tutacakları gövdene doğru çek.', 'Göğsünü destekten ayırmadan kollarını kontrollü uzat.']),
  ('machine-shoulder-press', 'beginner', array['Koltuğu tutacaklar omuz hizasında olacak şekilde ayarla.', 'Sırtını pede dayayıp tutacakları baş üstüne doğru it.', 'Omuzlarını yükseltmeden dirseklerini kontrollü biçimde bük.']),
  ('mountain-climber', 'intermediate', array['Ellerin omuz altında olacak şekilde sağlam plank pozisyonu al.', 'Bir dizini göğsüne çekerken diğer bacağını geride tut.', 'Kalçanı sabit tutarak bacaklarını kontrollü ve ritmik değiştir.']),
  ('neutral-grip-pulldown', 'beginner', array['Nötr tutuş aparatını kavrayıp koltuğa dengeli biçimde otur.', 'Omuzlarını aşağı alarak aparatı üst göğsüne doğru çek.', 'Gövdeni sallamadan kollarını kontrollü biçimde uzat.']),
  ('nordic-hamstring-curl', 'advanced', array['Dizlerinin üzerine geçip ayak bileklerini sağlam biçimde sabitle.', 'Kalça ve gövdeni aynı hizada tutarak dizlerinden öne doğru alçal.', 'Hamstringlerinle inişi yavaşlatıp ellerinle güvenli destek al.', 'Kontrollü biçimde başlangıç pozisyonuna dön.']),
  ('one-arm-dumbbell-row', 'beginner', array['Bir elin ve dizinle sehpadan destek alıp omurganı nötr tut.', 'Dumbbellı dirseğini geriye sürerek kalçana doğru çek.', 'Omzunu öne düşürmeden ağırlığı kontrollü biçimde indir.']),
  ('overhead-press', 'intermediate', array['Barı omuz önünde tutup ayaklarını dengeli biçimde yerleştir.', 'Karnını sıkıp barı başının üzerinden dikey hatta yukarı it.', 'Belini aşırı kavislendirmeden barı kontrollü biçimde omuzlarına indir.']),
  ('overhead-triceps-extension', 'beginner', array['Dumbbellı iki elinle başının üzerinde dengeli biçimde tut.', 'Üst kollarını sabit tutarak ağırlığı başının arkasına indir.', 'Dirseklerini açıp tricepslerini sıkarak dumbbellı yukarı kaldır.']),
  ('pallof-press', 'beginner', array['Kabloyu göğüs hizasına ayarla ve istasyona yan dur.', 'Aparatı göğsünde tutup ayaklarınla dengeli bir duruş kur.', 'Gövdenin dönmesine izin vermeden kollarını öne uzatıp geri çek.']),
  ('pec-deck-fly', 'beginner', array['Koltuğu dirsek pedleri göğüs hizasında olacak şekilde ayarla.', 'Sırtını desteğe yaslayıp kollarını göğüs önünde birleştir.', 'Göğüs gerilimini koruyarak kollarını kontrollü biçimde aç.']),
  ('plank', 'beginner', array['Dirseklerini omuzlarının altına yerleştirip ayaklarını geriye uzat.', 'Başından topuklarına kadar düz bir vücut hattı oluştur.', 'Karnını ve kalçanı sıkıp düzenli nefes alarak pozisyonu koru.']),
  ('preacher-curl', 'beginner', array['Üst kollarını preacher sehpasına yerleştirip EZ barı kavra.', 'Kollarını pedden ayırmadan barı omuzlarına doğru kaldır.', 'Biceps kontrolünü koruyarak barı yavaşça aşağı indir.']),
  ('pull-up', 'intermediate', array['Barı omuz genişliğinden biraz geniş tutup hareketsiz asıl.', 'Omuzlarını aşağı çekerek göğsünü bara doğru yükselt.', 'Gövdeni sallamadan kollarını kontrollü biçimde aç.']),
  ('push-up', 'beginner', array['Ellerini omuzlarının biraz dışına koyup plank pozisyonu al.', 'Vücudunu düz tutarak dirseklerini büküp göğsünü zemine yaklaştır.', 'Zemini iterek kontrollü biçimde başlangıç pozisyonuna dön.']),
  ('rear-delt-fly', 'intermediate', array['Dumbbellları tutup kalçadan eğilerek omurganı nötr tut.', 'Dirseklerini hafif kırık tutarak kollarını iki yana aç.', 'Gövdeni sabit tutup ağırlıkları kontrollü biçimde indir.']),
  ('reverse-crunch', 'beginner', array['Sırt üstü uzanıp kalça ve dizlerini bük.', 'Dizlerini göğsüne çekerek kalçanı zeminden hafifçe kaldır.', 'Belini kontrol ederek bacaklarını yavaşça başlangıca getir.']),
  ('reverse-curl', 'intermediate', array['EZ barı avuç içlerin aşağı bakacak şekilde kavra.', 'Dirseklerini gövdene sabitleyerek barı omuzlarına doğru kaldır.', 'Bileklerini düz tutup barı kontrollü biçimde indir.']),
  ('reverse-lunge', 'beginner', array['Dumbbellları yanlarında tutup ayakların kalça genişliğinde dur.', 'Bir ayağınla geriye adım atıp iki dizini kontrollü biçimde bük.', 'Öndeki ayağınla zemini itip başlangıç pozisyonuna dön.']),
  ('reverse-pec-deck', 'beginner', array['Makineye yüzün desteğe dönük olacak şekilde otur.', 'Tutacakları kavrayıp dirseklerini hafif kırık tutarak kollarını geriye aç.', 'Göğsünü destekten ayırmadan kollarını kontrollü biçimde kapat.']),
  ('romanian-deadlift', 'intermediate', array['Barı uyluk önünde tutup dizlerini hafifçe bük.', 'Kalçanı geriye göndererek barı bacaklarına yakın biçimde indir.', 'Omurganı nötr tutup kalçanı öne sürerek ayağa kalk.']),
  ('rope-overhead-triceps-extension', 'intermediate', array['Kablo ipini başının arkasında tutup istasyondan öne adım at.', 'Üst kollarını sabitleyerek dirseklerini öne doğru aç.', 'Kablo gerilimini koruyup ellerini kontrollü biçimde baş arkasına getir.']),
  ('rowing-machine', 'intermediate', array['Ayaklarını platforma sabitleyip tutacağı kolların açık halde kavra.', 'Bacaklarınla itip ardından gövdeni hafifçe aç ve tutacağı çek.', 'Önce kollarını uzatıp sonra dizlerini bükerek kontrollü biçimde geri dön.']),
  ('russian-twist', 'beginner', array['Dizlerin bükülü oturup gövdeni hafifçe geriye yatır.', 'Karnını sıkıp ellerini gövdenle birlikte bir yana döndür.', 'Kalçanı sabit tutarak kontrollü biçimde diğer yana geç.']),
  ('seated-cable-row', 'beginner', array['Ayaklarını platforma yerleştirip tutacağı kolların açık halde kavra.', 'Gövdeni sabit tutarak dirseklerini geriye çek ve tutacağı karına getir.', 'Omuzlarını öne düşürmeden kollarını kontrollü biçimde uzat.']),
  ('seated-calf-raise', 'beginner', array['Makineye oturup ayak parmak uçlarını platforma yerleştir.', 'Topuklarını aşağı indirip baldırlarında kontrollü gerilim oluştur.', 'Ayak parmaklarından güç alarak topuklarını mümkün olduğunca yükselt.']),
  ('seated-leg-curl', 'beginner', array['Makineyi dizlerin dönme noktasıyla hizalayarak otur.', 'Kalçanı koltukta tutup topuklarını aşağı ve geriye çek.', 'Hamstring kontrolünü koruyarak ağırlığı yavaşça başlangıca getir.']),
  ('side-plank', 'intermediate', array['Dirseğini omzunun altına koyup yan pozisyonda uzan.', 'Kalçanı kaldırarak başından ayaklarına düz bir hat oluştur.', 'Omzunu sabit tutup düzenli nefes alarak pozisyonu koru.']),
  ('single-arm-triceps-pushdown', 'beginner', array['Tekli kablo tutacağını kavrayıp dirseğini gövdene sabitle.', 'Dirseğini açarak tutacağı uyluğuna doğru aşağı it.', 'Üst kolunu oynatmadan tutacağı kontrollü biçimde yukarı bırak.']),
  ('single-leg-calf-raise', 'beginner', array['Tek ayağınla dengeli dur ve gerekirse sabit bir yerden destek al.', 'Topuğunu kontrollü biçimde aşağı indir.', 'Ayak parmaklarından güç alıp topuğunu mümkün olduğunca yükselt.']),
  ('single-leg-romanian-deadlift', 'advanced', array['Dumbbellı tutup tek ayağın üzerinde dengeni kur.', 'Destek bacağını hafif bükerek kalçadan öne eğil ve diğer bacağını geriye uzat.', 'Kalçanı zemine paralel tutup ağırlığı kontrollü biçimde indir.', 'Dengeni koruyarak kalçanı öne sür ve başlangıca dön.']),
  ('ski-erg', 'intermediate', array['Tutacakları baş üstünde kavrayıp ayaklarını dengeli yerleştir.', 'Kalçadan hafifçe kapanırken kollarını aşağı ve geriye çek.', 'Kollarını yukarı uzatıp gövdeni kontrollü biçimde başlangıca getir.']),
  ('skull-crusher', 'intermediate', array['Sehpaya uzanıp EZ barı göğüs üzerinde kolların açık tut.', 'Üst kollarını sabitleyerek barı alın hizasına doğru indir.', 'Dirseklerini açıp tricepslerini sıkarak barı yukarı kaldır.']),
  ('stair-climber', 'beginner', array['Makineye çıkıp uygun hız seviyesini seç ve hafif destek al.', 'Ayağını basamağa tam yerleştirerek düzenli adımlarla yüksel.', 'Gövdeni dik tutup ağırlığını tutacaklara vermeden tempoyu koru.']),
  ('standing-calf-raise', 'beginner', array['Omuzlarını makine pedlerine yerleştirip ayak uçlarını platforma koy.', 'Topuklarını kontrollü biçimde aşağı indir.', 'Ayak parmaklarından güç alıp topuklarını mümkün olduğunca yükselt.']),
  ('stationary-bike', 'beginner', array['Seleyi dizin pedalın altında hafif bükülü kalacağı yüksekliğe ayarla.', 'Ayaklarını pedallara yerleştirip uygun direnci seç.', 'Gövdeni dengede tutarak düzenli tempoda pedal çevir.']),
  ('straight-arm-pulldown', 'beginner', array['Üst kablo barını omuz genişliğinde tutup hafifçe öne eğil.', 'Dirseklerini çok az kırık ve sabit tutarak barı kalçana indir.', 'Gövdeni oynatmadan barı kontrollü biçimde yukarı bırak.']),
  ('sumo-deadlift', 'advanced', array['Ayaklarını geniş açıp parmaklarını dışa çevirerek barın önünde dur.', 'Kalçanı indirip barı bacaklarının içinden nötr omurgayla kavra.', 'Zemini itip diz ve kalçanı birlikte açarak barla ayağa kalk.', 'Barı bacaklarına yakın tutarak kontrollü biçimde yere indir.']),
  ('t-bar-row', 'intermediate', array['T bar tutacağını kavrayıp kalçadan eğil ve omurganı nötr tut.', 'Dirseklerini geriye sürerek tutacağı karın bölgesine çek.', 'Gövde açını koruyup ağırlığı kontrollü biçimde indir.']),
  ('thoracic-rotation', 'beginner', array['Ellerin omuz, dizlerin kalça altında olacak şekilde dört ayak dur.', 'Bir kolunu gövdenin altından karşı yana doğru uzat.', 'Aynı kolu tavana doğru açarken göğsünü kontrollü biçimde döndür.', 'Kalçanı sabit tutarak başlangıca dön ve taraf değiştir.']),
  ('treadmill-run', 'intermediate', array['Koşu bandına çıkıp güvenli bir başlangıç hızı seç.', 'Dik duruşla kısa ve dengeli adımlar kullanarak koş.', 'Hızını kontrollü biçimde ayarlayıp süre ve mesafeyi takip et.']),
  ('treadmill-walk', 'beginner', array['Koşu bandına çıkıp seviyene uygun hız ve eğim seç.', 'Dik durup doğal kol salınımıyla tempolu biçimde yürü.', 'Adımlarını dengeli tutup süre ve mesafeyi takip et.']),
  ('triceps-pushdown', 'beginner', array['Kablo aparatını kavrayıp dirseklerini gövdene sabitle.', 'Dirseklerini açarak aparatı uyluklarına doğru aşağı it.', 'Üst kollarını oynatmadan aparatı kontrollü biçimde yukarı bırak.']),
  ('walking-lunge', 'intermediate', array['Dumbbellları yanlarında tutup dik ve dengeli dur.', 'Öne uzun bir adım atıp arka dizini kontrollü biçimde zemine yaklaştır.', 'Öndeki ayağınla zemini itip diğer bacakla bir sonraki adıma geç.']),
  ('wide-grip-lat-pulldown', 'beginner', array['Barı omuz genişliğinden daha geniş tutup koltuğa yerleş.', 'Omuzlarını aşağı alarak barı üst göğsüne doğru çek.', 'Gövdeni sabit tutup barı kontrollü biçimde yukarı bırak.']),
  ('worlds-greatest-stretch', 'intermediate', array['Bir ayağını ellerinin yanına alarak uzun lunge pozisyonu kur.', 'Arka dizini uzatıp kalçanı kontrollü biçimde aşağı yaklaştır.', 'Öndeki bacağın tarafındaki kolu tavana açarak gövdeni döndür.', 'Kontrollü biçimde başlangıca dön ve taraf değiştir.']);

create temporary table exercise_metadata_baseline on commit drop as
select
  id,
  slug,
  name,
  primary_muscle_group,
  secondary_muscle_groups,
  equipment,
  exercise_type,
  description,
  is_active,
  created_at,
  updated_at
from public.exercises;

do $$
begin
  if (select count(*) from exercise_metadata_backfill) <> 110 then
    raise exception 'Exercise metadata mapping must contain exactly 110 rows.';
  end if;

  if (select count(*) from public.exercises) <> 110 then
    raise exception 'Expected exactly 110 exercises before metadata backfill.';
  end if;

  if exists (
    select 1
    from exercise_metadata_backfill metadata
    full join public.exercises exercise using (slug)
    where metadata.slug is null or exercise.slug is null
  ) then
    raise exception 'Exercise metadata mapping and exercise catalog slugs do not match.';
  end if;

  if exists (
    select 1
    from exercise_metadata_backfill
    where difficulty not in ('beginner', 'intermediate', 'advanced')
  ) then
    raise exception 'Exercise metadata mapping contains an invalid difficulty.';
  end if;

  if exists (
    select 1
    from exercise_metadata_backfill
    where cardinality(instructions) < 3
       or cardinality(instructions) > 6
       or exists (
         select 1
         from unnest(instructions) instruction
         where btrim(instruction) = ''
       )
  ) then
    raise exception 'Exercise instructions must contain 3 to 6 non-empty steps.';
  end if;
end
$$;

alter table public.exercises disable trigger set_exercises_updated_at;

update public.exercises exercise
set
  difficulty = metadata.difficulty,
  instructions = metadata.instructions
from exercise_metadata_backfill metadata
where exercise.slug = metadata.slug
  and (
    exercise.difficulty is distinct from metadata.difficulty
    or exercise.instructions is distinct from metadata.instructions
  );

alter table public.exercises enable trigger set_exercises_updated_at;

do $$
begin
  if exists (
    select 1
    from exercise_metadata_backfill metadata
    join public.exercises exercise using (slug)
    where exercise.difficulty is distinct from metadata.difficulty
       or exercise.instructions is distinct from metadata.instructions
  ) then
    raise exception 'Exercise metadata backfill verification failed.';
  end if;

  if exists (
    select * from exercise_metadata_baseline
    except
    select
      id,
      slug,
      name,
      primary_muscle_group,
      secondary_muscle_groups,
      equipment,
      exercise_type,
      description,
      is_active,
      created_at,
      updated_at
    from public.exercises
  ) or exists (
    select
      id,
      slug,
      name,
      primary_muscle_group,
      secondary_muscle_groups,
      equipment,
      exercise_type,
      description,
      is_active,
      created_at,
      updated_at
    from public.exercises
    except
    select * from exercise_metadata_baseline
  ) then
    raise exception 'Exercise metadata backfill changed protected exercise fields.';
  end if;
end
$$;

commit;
