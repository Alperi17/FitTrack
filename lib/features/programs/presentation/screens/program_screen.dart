import 'package:fittrack/app/router/app_router.dart';
import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/programs/presentation/screens/program_detail_screen.dart';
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
      data: (programs) => RefreshIndicator(
        onRefresh: () => ref.refresh(programCatalogProvider.future),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
          itemCount: programs.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _ProgramCatalogItem(
            program: programs[index],
            onPressed: () async {
              final joined = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (context) =>
                      ProgramDetailScreen(templateId: programs[index].id),
                ),
              );
              if (joined == true) onJoined();
            },
          ),
        ),
      ),
    );
  }
}

class _ProgramCatalogItem extends StatelessWidget {
  const _ProgramCatalogItem({required this.program, required this.onPressed});

  final TrainingProgram program;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _goalColor(program.goal).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      _goalIcon(program.goal),
                      color: _goalColor(program.goal),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (program.isRecommended)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Text(
                              'SANA ÖNERİLEN',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        Text(
                          program.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                program.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  _InfoLabel(
                    icon: Icons.calendar_view_week_outlined,
                    text: '${program.daysPerWeek} gün/hafta',
                  ),
                  _InfoLabel(
                    icon: Icons.signal_cellular_alt,
                    text: _levelLabel(program.level),
                  ),
                  _InfoLabel(
                    icon: Icons.fitness_center,
                    text: '${program.exerciseCount} egzersiz',
                  ),
                ],
              ),
            ],
          ),
        ),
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

class _InfoLabel extends StatelessWidget {
  const _InfoLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17),
        const SizedBox(width: 5),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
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

Color _goalColor(String goal) => switch (goal) {
  'weight_loss' => const Color(0xFFE05A33),
  'muscle_gain' => const Color(0xFF287DB5),
  'strength_gain' => const Color(0xFF8A5A9B),
  _ => const Color(0xFF16856B),
};

IconData _goalIcon(String goal) => switch (goal) {
  'weight_loss' => Icons.local_fire_department_outlined,
  'muscle_gain' => Icons.fitness_center,
  'strength_gain' => Icons.bolt_outlined,
  _ => Icons.directions_run,
};
