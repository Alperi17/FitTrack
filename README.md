# FitTrack

Android ve iOS icin Flutter tabanli bireysel fitness takip uygulamasi.

## Calistirma

Supabase baglantisi derleme zamani degiskenleriyle verilir:

```powershell
flutter run --dart-define=SUPABASE_URL=https://PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Degerler verilmezse Phase 0 uygulama kabugu Supabase'e baglanmadan acilir. Eski Supabase projeleri icin `SUPABASE_ANON_KEY` geriye uyumlu fallback olarak kabul edilir. Veri kullanan feature'lar `supabaseClientProvider` uzerinden service ve repository katmanlarina baglanacaktir.

## Mimari akis

```text
Screen / Widget
  -> Riverpod Controller / Notifier
  -> Repository
  -> Service
  -> SupabaseClient
```

UI katmaninda dogrudan Supabase sorgusu yapilmaz. Veritabani migration ve seed dosyalari `supabase/migrations` altindadir.
