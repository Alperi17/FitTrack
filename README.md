# FitTrack

[![Flutter CI](https://github.com/Alperi17/FitTrack/actions/workflows/flutter.yml/badge.svg)](https://github.com/Alperi17/FitTrack/actions/workflows/flutter.yml)

Flutter ve Supabase kullanılarak geliştirilen kişisel fitness takip uygulaması.

FitTrack; antrenman programlama, workout takibi, beslenme, su takibi, ilerleme, AI Coach, bildirimler ve hafif gamification özelliklerini tek bir mobil uygulamada birleştirir.

## ✨ Özellikler

### 🔐 Authentication & Profile
- Email/password authentication
- Recovery ve verification akışları
- Profil ve kişisel bilgi yönetimi
- Kilo ve fitness hedefleri

### 🏋️ Workout
- Egzersiz kütüphanesi
- Program tabanlı antrenman planlama
- Workout session ve set takibi
- Aktif workout'a devam etme
- Dashboard üzerinden workout başlatma/devam etme
- Workout geçmişi
- Personal records (PR)
- Aktif workout sırasında program değişikliğini engelleme

### 📋 Program Management
- Program seçimi
- Aktif program özelleştirme
- Egzersiz ekleme, düzenleme ve silme
- Strength, cardio ve mobility hedefleri

### 🍎 Nutrition
- Günlük kalori ve makro takibi
- Besin kataloğu
- Favori besinler
- Özel besinler
- Beslenme kayıtlarını ekleme, düzenleme ve silme

### 💧 Hydration
- Günlük su takibi
- Su hedefi

### 📈 Progress
- Kilo takibi ve grafikler
- Workout geçmişi
- Personal records
- Bel, göğüs, kol, kalça ve bacak ölçümleri
- 7/30 günlük vücut ölçümü geçmişi ve değişim takibi

### 🤖 AI Coach
- Kullanıcının mevcut verilerini kullanan fitness asistanı
- Workout, nutrition, program ve progress context
- Progressive overload analizi
- Nutrition recommendation routing
- Gemini tabanlı yanıtlar

### 🔔 Notifications
- Workout hatırlatıcıları
- Öğün hatırlatıcıları
- Günlük kalori hatırlatıcıları
- Auth lifecycle cleanup

### 🎮 Gamification Lite
- Tamamlanan workout başına 100 XP
- Level sistemi
- Haftalık workout streak
- 5 achievement
- Dashboard gamification kartı

## 🛠️ Tech Stack

| Teknoloji | Kullanım |
|---|---|
| Flutter | Mobil uygulama framework'ü |
| Dart | Uygulama dili |
| Supabase | Authentication, PostgreSQL ve backend |
| Riverpod | State management |
| fl_chart | İlerleme ve ölçüm grafikleri |
| Gemini | AI Coach |
| Android | Doğrulanmış mobil platform |
| iOS | Flutter platform scaffold'u; entegrasyon ve QA kapsam dışı |

## 🏗️ Architecture

Feature-oriented bir mimari kullanılmaktadır.

```text
Screen / Widget
    ↓
Riverpod Controller / Notifier
    ↓
Repository
    ↓
Service
    ↓
Supabase Client
```

Ana feature yapısı:

```text
lib/
├── app/
├── core/
└── features/
    ├── ai_coach/
    ├── auth/
    ├── dashboard/
    ├── exercises/
    ├── gamification/
    ├── nutrition/
    ├── notifications/
    ├── programs/
    ├── profile/
    ├── progress/
    └── workouts/
```

UI katmanında doğrudan Supabase sorguları yapılmaz. Veri erişimi service/repository katmanları üzerinden gerçekleştirilir.

## 🧪 Verification

Phase 8.7 final verification:

- **317/317 Flutter tests passed**
- `dart analyze` → **No issues found**
- `git diff --check` → **clean**
- Android debug APK → **successfully built**

## 📌 Development Checkpoints

Major milestones Git tags ile korunmaktadır:

```text
phase-8.2A-checkpoint
phase-8.2-complete
phase-8.3-complete
phase-8.4-complete
phase-8.5-complete
phase-8.6-complete
phase-8.7-complete
```

Latest milestone: **Phase 8.7 — Gamification Lite**

## 🚀 Getting Started

### Gereksinimler

- Flutter SDK
- Dart SDK
- Android development environment
- Supabase project

### Kurulum

```bash
git clone https://github.com/Alperi17/FitTrack.git
cd FitTrack
flutter pub get
```

### Supabase backend kurulumu

Repository, veritabanı migration'larını ve `ai-coach` Edge Function'ını içerir. Supabase CLI'ı proje bağımlılığı üzerinden çalıştırmak için:

```powershell
npm install
npx supabase login
npx supabase link --project-ref YOUR_PROJECT_REF
npx supabase db push
```

AI Coach için Gemini secret'larını tanımlayıp Edge Function'ı deploy edin:

```powershell
npx supabase secrets set GEMINI_API_KEY=YOUR_GEMINI_API_KEY GEMINI_MODEL=gemini-3.6-flash
npx supabase functions deploy ai-coach
```

Yerel Edge Function geliştirmesinde `supabase/functions/.env.example` dosyasını `.env` olarak kopyalayın ve yalnız yerel değerlerle doldurun. `.env` dosyaları Git tarafından izlenmez.

### Uygulamayı çalıştırma

Supabase bağlantısı build-time değişkenleriyle verilir:

```powershell
flutter run --dart-define=SUPABASE_URL=https://PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
```

Eski Supabase projeleri için `SUPABASE_ANON_KEY` geriye dönük fallback olarak desteklenir.

CI, Flutter `3.44.0` ile `flutter analyze` ve tüm Flutter testlerini her push ve pull request'te çalıştırır.

## 🔒 Security

Runtime credentials ve secret değerleri source control'e eklenmemelidir.

- API key'leri commit etmeyin.
- Supabase service-role key'i commit etmeyin.
- Şifreleri veya diğer private credential'ları repository'ye eklemeyin.

## 📱 Project Status

**Completed MVP**

FitTrack'in planlanan MVP özellikleri tamamlanmıştır. Proje şu aşamada store-release ürünü yerine tamamlanmış bir fitness-tracking MVP olarak konumlandırılmıştır.

## 👤 Author

**Alper**

GitHub: https://github.com/Alperi17
