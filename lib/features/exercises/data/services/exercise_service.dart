import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class ExerciseDataSource {
  Future<List<Map<String, dynamic>>> loadActiveExercises();
}

class ExerciseService implements ExerciseDataSource {
  const ExerciseService(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Map<String, dynamic>>> loadActiveExercises() async {
    if (_client.auth.currentUser == null) {
      throw const AuthException('Oturum bulunamadı.');
    }
    return _client
        .from('exercises')
        .select(
          'id, name, slug, primary_muscle_group, secondary_muscle_groups, '
          'equipment, exercise_type, description, is_active',
        )
        .eq('is_active', true)
        .order('name', ascending: true);
  }
}
