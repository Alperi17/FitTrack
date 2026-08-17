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

  @override
  String get checkEmailTitle => 'E-postanı kontrol et';

  @override
  String get checkEmailDescription =>
      'Hesabını etkinleştirmek için doğrulama bağlantısını aç.';

  @override
  String get resendVerification => 'Doğrulama e-postasını yeniden gönder';

  @override
  String get verificationEmailResent =>
      'Doğrulama e-postası yeniden gönderildi.';

  @override
  String resendCooldown(int seconds) {
    return '$seconds saniye sonra yeniden gönderebilirsin';
  }

  @override
  String get forgotPassword => 'Şifremi unuttum';

  @override
  String get resetPasswordTitle => 'Şifreni sıfırla';

  @override
  String get resetPasswordDescription =>
      'Şifre yenileme bağlantısını göndereceğimiz e-posta adresini gir.';

  @override
  String get sendResetLink => 'Sıfırlama bağlantısı gönder';

  @override
  String get resetEmailSent =>
      'Şifre yenileme bağlantısı e-posta adresine gönderildi.';

  @override
  String get backToSignIn => 'Girişe dön';

  @override
  String get newPasswordTitle => 'Yeni şifre belirle';

  @override
  String get newPasswordDescription =>
      'Hesabın için en az 8 karakterli yeni bir şifre oluştur.';

  @override
  String get newPassword => 'Yeni şifre';

  @override
  String get confirmPassword => 'Yeni şifreyi doğrula';

  @override
  String get passwordsDoNotMatch => 'Şifreler eşleşmiyor.';

  @override
  String get updatePassword => 'Şifreyi güncelle';

  @override
  String get passwordUpdated => 'Şifren güncellendi.';

  @override
  String get invalidAuthLink =>
      'Bu bağlantı geçersiz veya süresi dolmuş. Lütfen yeni bir bağlantı iste.';

  @override
  String get dismiss => 'Kapat';
}
