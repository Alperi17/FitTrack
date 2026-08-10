# Feature yapisi

Her ozellik ihtiyaci kadar katman kullanir:

- `presentation`: Screen/widget ve Riverpod controller/notifier dosyalari.
- `domain`: UI'dan bagimsiz modeller ve repository sozlesmeleri.
- `data`: Repository implementasyonlari, DTO/mapping ve Supabase servisleri.

Bagimlilik yonu `presentation -> domain repository -> data repository -> service -> Supabase` seklindedir. UI dosyalari `SupabaseClient` veya tablo adlarini bilmez.

V1 modulleri: `auth`, `onboarding`, `workouts`, `exercises`, `nutrition`, `progress`, `profile` ve `notifications`. Bu moduller kendi feature klasorlerinde Phase 2 ve sonrasinda ihtiyac oldukca katmanlandirilacaktir.

- Authentication sorgulari `auth/data/services` altinda `SupabaseClient.auth` kullanir.
- Feature veritabani sorgulari ilgili feature'in `data/services` katmaninda tutulur.
- Gelecekteki egzersiz medyasi storage erisimi `exercises/data/services` altinda kapsullenir.
- Lokal bildirim planlama ve Supabase tercih kayitlari `notifications/data/services` altinda ayri servisler olarak tutulur.
