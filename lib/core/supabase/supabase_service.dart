import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class SupabaseService {
  const SupabaseService(this.client);

  @protected
  final SupabaseClient client;
}
