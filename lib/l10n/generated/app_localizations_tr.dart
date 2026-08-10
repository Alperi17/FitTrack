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
}
