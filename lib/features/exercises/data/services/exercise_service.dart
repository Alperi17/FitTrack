import 'package:supabase_flutter/supabase_flutter.dart';

typedef ExerciseDetailData = ({
  Map<String, dynamic> exercise,
  List<Map<String, dynamic>> media,
});

abstract interface class ExerciseDataSource {
  Future<List<Map<String, dynamic>>> loadActiveExercises();

  Future<ExerciseDetailData?> loadExerciseDetail(String exerciseId);
}

class ExerciseService implements ExerciseDataSource {
  const ExerciseService(this._client);

  static const _mediaBucket = 'exercise-media';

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

  @override
  Future<ExerciseDetailData?> loadExerciseDetail(String exerciseId) async {
    if (_client.auth.currentUser == null) {
      throw const AuthException('Oturum bulunamadı.');
    }

    final exercise = await _client
        .from('exercises')
        .select(
          'id, name, slug, primary_muscle_group, secondary_muscle_groups, '
          'equipment, exercise_type, description, difficulty, instructions, '
          'is_active',
        )
        .eq('id', exerciseId)
        .eq('is_active', true)
        .maybeSingle();

    if (exercise == null) return null;

    final media = await _client
        .from('exercise_media')
        .select(
          'id, exercise_id, media_type, storage_path, thumbnail_path, '
          'sort_order, is_active',
        )
        .eq('exercise_id', exerciseId)
        .eq('is_active', true)
        .order('sort_order', ascending: true)
        .order('id', ascending: true);

    final resolvedMedia = media
        .map((raw) {
          final item = Map<String, dynamic>.from(raw);
          final storagePath = item['storage_path'] as String;
          final uri = Uri.tryParse(storagePath);
          item['public_url'] = uri != null && uri.hasScheme
              ? storagePath
              : _client.storage.from(_mediaBucket).getPublicUrl(storagePath);
          return item;
        })
        .toList(growable: false);

    return (
      exercise: Map<String, dynamic>.from(exercise),
      media: resolvedMedia,
    );
  }
}
