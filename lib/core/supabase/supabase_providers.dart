import 'package:fittrack/core/error/app_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  throw const ConfigurationException(
    'Supabase client başlatılmadan kullanılamaz.',
  );
});
