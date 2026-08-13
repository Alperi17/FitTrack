import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/presentation/controllers/program_action_controller.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgramDetailScreen extends ConsumerStatefulWidget {
  const ProgramDetailScreen({super.key, required this.templateId});

  final String templateId;

  @override
  ConsumerState<ProgramDetailScreen> createState() =>
      _ProgramDetailScreenState();
}

class _ProgramDetailScreenState extends ConsumerState<ProgramDetailScreen> {
  bool _isConfirming = false;

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(programDetailProvider(widget.templateId));
    final action = ref.watch(programActionControllerProvider);
    final activeProgram = ref.watch(activeProgramProvider);
    final activeWorkout = ref.watch(activeWorkoutProvider);

    ref.listen(programActionControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_joinErrorMessage(next.error!))));
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Program detayı')),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => AppErrorView(
          message: 'Program detayı yüklenemedi.',
          onRetry: () =>
              ref.invalidate(programDetailProvider(widget.templateId)),
        ),
        data: (program) => _ProgramDetailContent(
          program: program,
          isJoining:
              action.isLoading ||
              _isConfirming ||
              activeProgram.isLoading ||
              activeWorkout.isLoading,
          onJoin: () => _joinProgram(program, activeProgram, activeWorkout),
        ),
      ),
    );
  }

  Future<void> _joinProgram(
    TrainingProgram program,
    AsyncValue<TrainingProgram?> activeProgram,
    AsyncValue<WorkoutSessionModel?> activeWorkout,
  ) async {
    if (_isConfirming || ref.read(programActionControllerProvider).isLoading) {
      return;
    }

    if (activeProgram.hasError || activeWorkout.hasError) {
      _showMessage('Program ve antrenman durumu doğrulanamadı.');
      return;
    }

    if (activeWorkout.value != null) {
      _showMessage(
        'Devam eden bir antrenmanın var. Programını değiştirmeden önce '
        'mevcut antrenmanı tamamla veya iptal et.',
      );
      return;
    }

    final currentProgram = activeProgram.value;
    if (currentProgram != null &&
        currentProgram.sourceTemplateId != program.id) {
      setState(() => _isConfirming = true);
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Programı değiştir?'),
          content: Text(
            'Şu anda ${currentProgram.title} programını kullanıyorsun.\n\n'
            'Bu programa geçersen mevcut aktif programın değiştirilecek.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Programı Değiştir'),
            ),
          ],
        ),
      );
      if (mounted) setState(() => _isConfirming = false);
      if (confirmed != true || !mounted) return;
    }

    final joined = await ref
        .read(programActionControllerProvider.notifier)
        .joinProgram(program.id);
    if (joined && mounted) Navigator.of(context).pop(true);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

String _joinErrorMessage(Object error) {
  if (error is DatabaseException &&
      error.message.contains('active_workout_exists')) {
    return 'Devam eden bir antrenmanın var. Programını değiştirmeden önce '
        'mevcut antrenmanı tamamla veya iptal et.';
  }
  return 'Programa katılma işlemi tamamlanamadı.';
}

class _ProgramDetailContent extends StatelessWidget {
  const _ProgramDetailContent({
    required this.program,
    required this.isJoining,
    required this.onJoin,
  });

  final TrainingProgram program;
  final bool isJoining;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Text(
                program.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                program.description,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Icon(
                    Icons.account_tree_outlined,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    program.splitLabel,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _DetailMetric(
                      icon: Icons.calendar_view_week_outlined,
                      value: '${program.daysPerWeek}',
                      label: 'gün/hafta',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DetailMetric(
                      icon: Icons.fitness_center,
                      value: '${program.exerciseCount}',
                      label: 'egzersiz',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DetailMetric(
                      icon: Icons.signal_cellular_alt,
                      value: _levelLabel(program.level),
                      label: 'seviye',
                    ),
                  ),
                ],
              ),
              if (program.equipment.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(
                  'Gerekli ekipman',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: program.equipment
                      .map((equipment) => Chip(label: Text(equipment)))
                      .toList(),
                ),
              ],
              const SizedBox(height: 24),
              Text(
                'Program günleri',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              ...program.days.map(
                (day) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _ProgramDaySection(day: day),
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),
            child: FilledButton.icon(
              onPressed: isJoining ? null : onJoin,
              icon: isJoining
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_task),
              label: const Text('Bu programa katıl'),
            ),
          ),
        ),
      ],
    );
  }
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ProgramDaySection extends StatelessWidget {
  const _ProgramDaySection({required this.day});

  final ProgramDay day;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 14),
      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      collapsedBackgroundColor: Theme.of(
        context,
      ).colorScheme.surfaceContainerLow,
      title: Text(
        day.title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text('${day.exercises.length} egzersiz'),
      children: day.exercises
          .map(
            (exercise) => Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('${exercise.sortOrder}'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${exercise.targetLabel} · ${exercise.equipment}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

String _levelLabel(String value) => switch (value) {
  'beginner' => 'Başlangıç',
  'intermediate' => 'Orta',
  'advanced' => 'İleri',
  _ => value,
};
