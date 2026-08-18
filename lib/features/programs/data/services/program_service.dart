import 'package:supabase_flutter/supabase_flutter.dart';

class ProgramCatalogRawData {
  const ProgramCatalogRawData({
    required this.templates,
    required this.userTargets,
  });

  final List<Map<String, dynamic>> templates;
  final Map<String, dynamic>? userTargets;
}

abstract interface class ProgramDataSource {
  Future<ProgramCatalogRawData> loadCatalog();

  Future<Map<String, dynamic>> loadTemplate(String templateId);

  Future<Map<String, dynamic>?> loadActiveProgram();

  Future<String> joinProgram(String templateId);

  Future<void> addExercise(String programDayId, Map<String, dynamic> payload);

  Future<void> updateExercise(
    String programExerciseId,
    Map<String, dynamic> payload,
  );

  Future<void> deleteExercise(String programExerciseId);
}

class ProgramService implements ProgramDataSource {
  const ProgramService(this._client);

  final SupabaseClient _client;

  static const _templateSelection = '''
    id,
    title,
    description,
    goal,
    level,
    days_per_week,
    split_type,
    equipment_requirements,
    program_template_days (
      id,
      day_number,
      title,
      description,
      program_template_exercises (
        id,
        sort_order,
        target_sets,
        target_reps_min,
        target_reps_max,
        target_duration_seconds,
        target_distance_km,
        rest_seconds,
        exercise:exercises (
          id,
          name,
          primary_muscle_group,
          equipment,
          exercise_type
        )
      )
    )
  ''';

  @override
  Future<ProgramCatalogRawData> loadCatalog() async {
    final user = _requireUser();
    final templates = await _client
        .from('program_templates')
        .select(_templateSelection)
        .eq('is_active', true)
        .order('title');
    final targets = await _client
        .from('user_targets')
        .select('main_goal, training_level')
        .eq('user_id', user.id)
        .maybeSingle();

    return ProgramCatalogRawData(templates: templates, userTargets: targets);
  }

  @override
  Future<Map<String, dynamic>> loadTemplate(String templateId) async {
    _requireUser();
    return _client
        .from('program_templates')
        .select(_templateSelection)
        .eq('id', templateId)
        .eq('is_active', true)
        .single();
  }

  @override
  Future<Map<String, dynamic>?> loadActiveProgram() async {
    final user = _requireUser();
    return _client
        .from('user_programs')
        .select('''
          id,
          source_template_id,
          name,
          description,
          source:program_templates (
            goal,
            level,
            days_per_week,
            split_type,
            equipment_requirements
          ),
          user_program_days (
            id,
            day_number,
            title,
            scheduled_weekday,
            user_program_exercises (
              id,
              sort_order,
              target_sets,
              target_reps_min,
              target_reps_max,
              target_duration_seconds,
              target_distance_km,
              rest_seconds,
              exercise:exercises (
                id,
                name,
                primary_muscle_group,
                equipment,
                exercise_type
              )
            )
          )
        ''')
        .eq('user_id', user.id)
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();
  }

  @override
  Future<String> joinProgram(String templateId) async {
    _requireUser();
    final response = await _client.rpc<String>(
      'join_program_template',
      params: {'p_template_id': templateId},
    );
    return response;
  }

  @override
  Future<void> addExercise(
    String programDayId,
    Map<String, dynamic> payload,
  ) async {
    _requireUser();
    final lastExercise = await _client
        .from('user_program_exercises')
        .select('sort_order')
        .eq('user_program_day_id', programDayId)
        .order('sort_order', ascending: false)
        .limit(1)
        .maybeSingle();
    final lastSortOrder = (lastExercise?['sort_order'] as num?)?.toInt() ?? 0;

    await _client.from('user_program_exercises').insert({
      'user_program_day_id': programDayId,
      ...payload,
      'sort_order': lastSortOrder + 1,
    });
  }

  @override
  Future<void> updateExercise(
    String programExerciseId,
    Map<String, dynamic> payload,
  ) async {
    _requireUser();
    await _client
        .from('user_program_exercises')
        .update(payload)
        .eq('id', programExerciseId)
        .select('id')
        .single();
  }

  @override
  Future<void> deleteExercise(String programExerciseId) async {
    _requireUser();
    await _client
        .from('user_program_exercises')
        .delete()
        .eq('id', programExerciseId)
        .select('id')
        .single();
  }

  User _requireUser() {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadı.');
    return user;
  }
}
