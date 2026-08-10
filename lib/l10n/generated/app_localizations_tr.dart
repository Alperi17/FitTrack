// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'FitTrack';

  @override
  String get foundationReady => 'Uygulama altyapısı hazır';

  @override
  String get unexpectedError => 'Beklenmeyen bir hata oluştu.';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get authSubtitle =>
      'Antrenman ve beslenme planına kaldığın yerden devam et.';

  @override
  String get signIn => 'Giriş yap';

  @override
  String get signUp => 'Kayıt ol';

  @override
  String get signOut => 'Çıkış yap';

  @override
  String get email => 'E-posta';

  @override
  String get password => 'Şifre';

  @override
  String get showPassword => 'Şifreyi göster';

  @override
  String get hidePassword => 'Şifreyi gizle';

  @override
  String get invalidEmail => 'Geçerli bir e-posta adresi gir.';

  @override
  String get passwordTooShort => 'Şifre en az 8 karakter olmalı.';

  @override
  String get authError =>
      'İşlem tamamlanamadı. Bilgilerini kontrol edip tekrar dene.';

  @override
  String get confirmationEmailSent =>
      'Doğrulama bağlantısı e-posta adresine gönderildi.';
}
