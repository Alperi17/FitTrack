import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/presentation/screens/exercise_picker_screen.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/presentation/controllers/program_edit_controller.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgramDayEditorScreen extends ConsumerWidget {
  const ProgramDayEditorScreen({super.key, required this.dayId});

  final String dayId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final program = ref.watch(activeProgramProvider);
    final activeWorkout = ref.watch(activeWorkoutProvider);
    final editState = ref.watch(programEditControllerProvider);

    ref.listen(programEditControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_editErrorMessage(next.error!))));
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Program gününü düzenle')),
      body: program.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => AppErrorView(
          message: 'Program günü yüklenemedi.',
          onRetry: () => ref.invalidate(activeProgramProvider),
        ),
        data: (value) {
          final day = value?.days.where((item) => item.id == dayId).firstOrNull;
          if (day == null) {
            return const AppErrorView(message: 'Program günü bulunamadı.');
          }
          final isLocked =
              activeWorkout.isLoading || activeWorkout.value != null;
          if (activeWorkout.hasError) {
            return AppErrorView(
              message: 'Aktif antrenman durumu doğrulanamadı.',
              onRetry: () => ref.invalidate(activeWorkoutProvider),
            );
          }
          return _EditorContent(
            day: day,
            isLocked: isLocked,
            showLockMessage: activeWorkout.value != null,
            isSaving: editState.isLoading,
            onAdd: () => _addExercise(context, ref, day),
            onEdit: (exercise) => _editExercise(context, ref, exercise),
            onDelete: (exercise) => _deleteExercise(context, ref, exercise),
          );
        },
      ),
    );
  }

  Future<void> _addExercise(
    BuildContext context,
    WidgetRef ref,
    ProgramDay day,
  ) async {
    final selected = await ExercisePickerScreen.show(context);
    if (selected == null || !context.mounted) return;
    final input = await showDialog<ProgramExerciseInput>(
      context: context,
      builder: (context) => _ExerciseTargetDialog.forCatalog(selected),
    );
    if (input == null || !context.mounted) return;
    await ref
        .read(programEditControllerProvider.notifier)
        .addExercise(day.id, input);
  }

  Future<void> _editExercise(
    BuildContext context,
    WidgetRef ref,
    ProgramExercise exercise,
  ) async {
    final input = await showDialog<ProgramExerciseInput>(
      context: context,
      builder: (context) => _ExerciseTargetDialog.forExercise(exercise),
    );
    if (input == null || !context.mounted) return;
    await ref
        .read(programEditControllerProvider.notifier)
        .updateExercise(exercise.id, input);
  }

  Future<void> _deleteExercise(
    BuildContext context,
    WidgetRef ref,
    ProgramExercise exercise,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Egzersizi sil?'),
        content: Text('${exercise.name} bu program gününden kaldırılacak.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref
        .read(programEditControllerProvider.notifier)
        .deleteExercise(exercise.id);
  }
}

class _EditorContent extends StatelessWidget {
  const _EditorContent({
    required this.day,
    required this.isLocked,
    required this.showLockMessage,
    required this.isSaving,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final ProgramDay day;
  final bool isLocked;
  final bool showLockMessage;
  final bool isSaving;
  final VoidCallback onAdd;
  final ValueChanged<ProgramExercise> onEdit;
  final ValueChanged<ProgramExercise> onDelete;

  @override
  Widget build(BuildContext context) {
    final disabled = isLocked || isSaving;
    return Column(
      children: [
        if (showLockMessage)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: const Row(
              children: [
                Icon(Icons.lock_outline),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ProgramEditController.activeWorkoutMessage,
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
            children: [
              Text(
                day.title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text('${day.exercises.length} egzersiz'),
              const SizedBox(height: 18),
              if (day.exercises.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(Icons.fitness_center, size: 44),
                      SizedBox(height: 12),
                      Text('Bu program gününde egzersiz yok.'),
                    ],
                  ),
                ),
              for (final exercise in day.exercises)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(exercise.name),
                    subtitle: Text(exercise.targetLabel),
                    leading: CircleAvatar(child: Text('${exercise.sortOrder}')),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          key: ValueKey('edit-${exercise.id}'),
                          tooltip: 'Hedefleri düzenle',
                          onPressed: disabled ? null : () => onEdit(exercise),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          key: ValueKey('delete-${exercise.id}'),
                          tooltip: 'Egzersizi sil',
                          onPressed: disabled ? null : () => onDelete(exercise),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const ValueKey('add-program-exercise'),
              onPressed: disabled ? null : onAdd,
              icon: isSaving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              label: const Text('Egzersiz ekle'),
            ),
          ),
        ),
      ],
    );
  }
}

class _ExerciseTargetDialog extends StatefulWidget {
  const _ExerciseTargetDialog({
    required this.exerciseId,
    required this.name,
    required this.exerciseType,
    this.exercise,
  });

  factory _ExerciseTargetDialog.forCatalog(ExerciseCatalogItem item) {
    return _ExerciseTargetDialog(
      exerciseId: item.id,
      name: item.name,
      exerciseType: item.exerciseType,
    );
  }

  factory _ExerciseTargetDialog.forExercise(ProgramExercise exercise) {
    return _ExerciseTargetDialog(
      exerciseId: exercise.exerciseId,
      name: exercise.name,
      exerciseType: exercise.exerciseType,
      exercise: exercise,
    );
  }

  final String exerciseId;
  final String name;
  final String exerciseType;
  final ProgramExercise? exercise;

  @override
  State<_ExerciseTargetDialog> createState() => _ExerciseTargetDialogState();
}

class _ExerciseTargetDialogState extends State<_ExerciseTargetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _sets;
  late final TextEditingController _repsMin;
  late final TextEditingController _repsMax;
  late final TextEditingController _duration;
  late final TextEditingController _distance;
  late final TextEditingController _rest;
  String? _targetError;

  bool get _isStrength => widget.exerciseType == 'strength';

  @override
  void initState() {
    super.initState();
    final exercise = widget.exercise;
    _sets = _controller(exercise?.targetSets ?? (_isStrength ? 3 : 1));
    _repsMin = _controller(exercise?.targetRepsMin ?? 8);
    _repsMax = _controller(exercise?.targetRepsMax ?? 12);
    _duration = _controller(
      exercise?.targetDurationSeconds ?? (_isStrength ? null : 600),
    );
    _distance = _controller(exercise?.targetDistanceKm);
    _rest = _controller(exercise?.restSeconds ?? (_isStrength ? 60 : 30));
  }

  @override
  void dispose() {
    _sets.dispose();
    _repsMin.dispose();
    _repsMax.dispose();
    _duration.dispose();
    _distance.dispose();
    _rest.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.exercise == null ? 'Egzersiz hedefi' : 'Hedefleri düzenle',
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              _numberField(_sets, 'Set', min: 1, max: 20),
              if (_isStrength) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _numberField(
                        _repsMin,
                        'Min tekrar',
                        min: 1,
                        max: 500,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _numberField(
                        _repsMax,
                        'Maks tekrar',
                        min: 1,
                        max: 500,
                      ),
                    ),
                  ],
                ),
              ] else ...[
                const SizedBox(height: 12),
                _numberField(
                  _duration,
                  'Süre (saniye)',
                  min: 1,
                  isRequired: false,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('target-distance'),
                  controller: _distance,
                  decoration: const InputDecoration(
                    labelText: 'Mesafe (km, isteğe bağlı)',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final parsed = double.tryParse(value.replaceAll(',', '.'));
                    return parsed == null || parsed <= 0
                        ? '0’dan büyük olmalı'
                        : null;
                  },
                ),
              ],
              const SizedBox(height: 12),
              _numberField(_rest, 'Dinlenme (saniye)', min: 0, max: 3600),
              if (_targetError != null) ...[
                const SizedBox(height: 10),
                Text(
                  _targetError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Vazgeç'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Kaydet')),
      ],
    );
  }

  Widget _numberField(
    TextEditingController controller,
    String label, {
    required int min,
    int? max,
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value == null || value.isEmpty) {
          return isRequired ? 'Zorunlu' : null;
        }
        final parsed = int.tryParse(value);
        if (parsed == null || parsed < min || (max != null && parsed > max)) {
          return max == null ? 'En az $min olmalı' : '$min-$max arası olmalı';
        }
        return null;
      },
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final input = ProgramExerciseInput(
      exerciseId: widget.exerciseId,
      exerciseType: widget.exerciseType,
      targetSets: int.parse(_sets.text),
      targetRepsMin: _isStrength ? int.parse(_repsMin.text) : null,
      targetRepsMax: _isStrength ? int.parse(_repsMax.text) : null,
      targetDurationSeconds: _isStrength || _duration.text.isEmpty
          ? null
          : int.parse(_duration.text),
      targetDistanceKm: _isStrength || _distance.text.isEmpty
          ? null
          : double.parse(_distance.text.replaceAll(',', '.')),
      restSeconds: int.parse(_rest.text),
    );
    final error = input.validate();
    if (error != null) {
      setState(() => _targetError = error);
      return;
    }
    Navigator.of(context).pop(input);
  }
}

TextEditingController _controller(Object? value) =>
    TextEditingController(text: value?.toString() ?? '');

String _editErrorMessage(Object error) {
  if (error is StateError &&
      error.message == ProgramEditController.activeWorkoutMessage) {
    return ProgramEditController.activeWorkoutMessage;
  }
  if (error is AppException) return 'Program değişikliği kaydedilemedi.';
  return 'Program değişikliği tamamlanamadı.';
}
