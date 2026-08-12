import 'package:fittrack/app/router/app_router.dart';
import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/programs/presentation/screens/program_detail_screen.dart';
import 'package:fittrack/features/programs/presentation/widgets/program_catalog_content.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/presentation/controllers/workout_controller.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum _ProgramView { active, catalog }

class ProgramScreen extends ConsumerStatefulWidget {
  const ProgramScreen({super.key});

  @override
  ConsumerState<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends ConsumerState<ProgramScreen> {
  var _view = _ProgramView.active;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Antrenman',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<_ProgramView>(
                  segments: const [
                    ButtonSegment(
                      value: _ProgramView.active,
                      icon: Icon(Icons.calendar_today_outlined),
                      label: Text('Programım'),
                    ),
                    ButtonSegment(
                      value: _ProgramView.catalog,
                      icon: Icon(Icons.explore_outlined),
                      label: Text('Programları keşfet'),
                    ),
                  ],
                  selected: {_view},
                  onSelectionChanged: (selection) {
                    setState(() => _view = selection.first);
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _view == _ProgramView.active
              ? _ActiveProgramView(
                  onExplore: () => setState(() => _view = _ProgramView.catalog),
                )
              : _ProgramCatalogView(
                  onJoined: () => setState(() => _view = _ProgramView.active),
                ),
        ),
      ],
    );
  }
}

class _ProgramCatalogView extends ConsumerWidget {
  const _ProgramCatalogView({required this.onJoined});

  final VoidCallback onJoined;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(programCatalogProvider);
    return catalog.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => AppErrorView(
        message: 'Programlar yüklenemedi.',
        onRetry: () => ref.invalidate(programCatalogProvider),
      ),
      data: (_) => ProgramCatalogContent(
        onProgramTap: (program) async {
          final joined = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (context) => ProgramDetailScreen(templateId: program.id),
            ),
          );
          if (joined == true) onJoined();
        },
      ),
    );
  }
}

class _ActiveProgramView extends ConsumerWidget {
  const _ActiveProgramView({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeProgram = ref.watch(activeProgramProvider);
    final activeWorkout = ref.watch(activeWorkoutProvider);
    return activeProgram.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => AppErrorView(
        message: 'Aktif program yüklenemedi.',
        onRetry: () => ref.invalidate(activeProgramProvider),
      ),
      data: (program) {
        if (program == null) {
          return _NoActiveProgram(onExplore: onExplore);
        }
        return activeWorkout.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => AppErrorView(
            message: 'Aktif antrenman yüklenemedi.',
            onRetry: () => ref.invalidate(activeWorkoutProvider),
          ),
          data: (workout) => RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                ref.refresh(activeProgramProvider.future),
                ref.refresh(activeWorkoutProvider.future),
              ]);
            },
            child: _ActiveProgramContent(
              program: program,
              activeWorkout: workout,
            ),
          ),
        );
      },
    );
  }
}

class _NoActiveProgram extends StatelessWidget {
  const _NoActiveProgram({required this.onExplore});

  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 70, 24, 120),
      children: [
        Icon(
          Icons.assignment_outlined,
          size: 58,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 18),
        Text(
          'Henüz aktif programın yok',
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text(
          'Hedefine uygun programı seçerek haftalık planını oluştur.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onExplore,
          icon: const Icon(Icons.explore_outlined),
          label: const Text('Programları keşfet'),
        ),
      ],
    );
  }
}

class _ActiveProgramContent extends StatelessWidget {
  const _ActiveProgramContent({
    required this.program,
    required this.activeWorkout,
  });

  final TrainingProgram program;
  final WorkoutSessionModel? activeWorkout;

  @override
  Widget build(BuildContext context) {
    final today = program.dayForWeekday(DateTime.now().weekday);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AKTİF PROGRAM',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                program.title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Text(
                '${program.daysPerWeek} gün/hafta · ${_levelLabel(program.level)}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Bugünkü antrenman',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        _TodayWorkout(day: today, activeWorkout: activeWorkout),
        const SizedBox(height: 22),
        Text(
          'Haftalık plan',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        ...program.days.map(
          (day) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _ScheduleDay(day: day),
          ),
        ),
      ],
    );
  }
}

class _TodayWorkout extends ConsumerWidget {
  const _TodayWorkout({required this.day, required this.activeWorkout});

  final ProgramDay? day;
  final WorkoutSessionModel? activeWorkout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: activeWorkout != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.play_circle_outline),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            activeWorkout!.dayName,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${activeWorkout!.completedSetCount}/${activeWorkout!.totalSetCount} set tamamlandı',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () =>
                        context.push(AppRoutes.workout(activeWorkout!.id)),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Antrenmana devam et'),
                  ),
                ),
              ],
            )
          : day == null
          ? const Row(
              children: [
                Icon(Icons.self_improvement),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Bugün dinlenme günü. Yenilenmeye zaman ayır.'),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.fitness_center),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        day!.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text('${day!.exercises.length} egzersiz'),
                  ],
                ),
                const SizedBox(height: 14),
                ...day!.exercises.map(
                  (exercise) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          child: Text('${exercise.sortOrder}.'),
                        ),
                        Expanded(
                          child: Text(
                            exercise.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(exercise.targetLabel),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: ref.watch(workoutControllerProvider).isLoading
                        ? null
                        : () async {
                            final sessionId = await ref
                                .read(workoutControllerProvider.notifier)
                                .startWorkout(day!.id);
                            if (sessionId != null && context.mounted) {
                              context.push(AppRoutes.workout(sessionId));
                            }
                          },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Antrenmanı başlat'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _ScheduleDay extends StatelessWidget {
  const _ScheduleDay({required this.day});

  final ProgramDay day;

  @override
  Widget build(BuildContext context) {
    final isToday = day.scheduledWeekday == DateTime.now().weekday;
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isToday ? colors.secondaryContainer : colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isToday ? colors.secondary : colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              _weekdayLabel(day.scheduledWeekday),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  '${day.exercises.length} egzersiz',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (isToday) const Icon(Icons.today_outlined),
        ],
      ),
    );
  }
}

String _levelLabel(String value) => switch (value) {
  'beginner' => 'Başlangıç',
  'intermediate' => 'Orta',
  'advanced' => 'İleri',
  _ => value,
};

String _weekdayLabel(int? value) => switch (value) {
  1 => 'Pazartesi',
  2 => 'Salı',
  3 => 'Çarşamba',
  4 => 'Perşembe',
  5 => 'Cuma',
  6 => 'Cumartesi',
  7 => 'Pazar',
  _ => 'Gün',
};
