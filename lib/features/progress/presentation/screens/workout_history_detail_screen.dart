import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:flutter/material.dart';

class WorkoutHistoryDetailScreen extends StatelessWidget {
  const WorkoutHistoryDetailScreen({required this.workout, super.key});

  final WorkoutHistoryItem workout;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Antrenman detayı')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            workout.title,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            _subtitle(workout),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          _WorkoutSummary(workout: workout),
          const SizedBox(height: 24),
          Text(
            'Egzersizler',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (workout.exercises.isEmpty)
            const _EmptyExercises()
          else
            for (var index = 0; index < workout.exercises.length; index++) ...[
              _ExerciseCard(index: index, exercise: workout.exercises[index]),
              if (index != workout.exercises.length - 1)
                const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }

  static String _subtitle(WorkoutHistoryItem workout) {
    final parts = <String>[
      ?workout.programName,
      ?workout.dayName,
      _date(workout.startedAt),
    ];
    return parts.join(' • ');
  }
}

class _WorkoutSummary extends StatelessWidget {
  const _WorkoutSummary({required this.workout});

  final WorkoutHistoryItem workout;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryMetric(
              icon: Icons.timer_outlined,
              label: 'Süre',
              value: _duration(workout.durationSeconds),
            ),
          ),
          Expanded(
            child: _SummaryMetric(
              icon: Icons.checklist_outlined,
              label: 'Set',
              value: '${workout.totalSetCount}',
            ),
          ),
          Expanded(
            child: _SummaryMetric(
              icon: Icons.fitness_center,
              label: 'Hacim',
              value: '${workout.totalVolumeKg.toStringAsFixed(0)} kg',
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 6),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({required this.index, required this.exercise});

  final int index;
  final WorkoutHistoryExercise exercise;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: colors.primaryContainer,
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  exercise.name,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${exercise.sets.length} set',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (exercise.sets.isEmpty)
            const Text('Tamamlanmış set yok.')
          else
            for (final set in exercise.sets)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 48,
                      child: Text(
                        'Set ${set.setNumber}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _setDescription(set),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    if (set.volumeKg > 0)
                      Text(
                        '${set.volumeKg.toStringAsFixed(0)} kg',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
          if (exercise.totalVolumeKg > 0) ...[
            Divider(height: 16, color: colors.outlineVariant),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Toplam hacim: ${exercise.totalVolumeKg.toStringAsFixed(0)} kg',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyExercises extends StatelessWidget {
  const _EmptyExercises();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: const Text(
        'Bu antrenmanda tamamlanmış egzersiz kaydı bulunmuyor.',
        textAlign: TextAlign.center,
      ),
    );
  }
}

String _setDescription(WorkoutHistorySet set) {
  final parts = <String>[];
  if (set.weightKg case final value?) {
    parts.add('${_number(value)} kg');
  }
  if (set.reps case final value?) parts.add('$value tekrar');
  if (set.durationSeconds case final value?) parts.add(_duration(value));
  if (set.distanceKm case final value?) parts.add('${_number(value)} km');
  return parts.isEmpty ? 'Değer girilmemiş' : parts.join(' × ');
}

String _number(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

String _duration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  final remainingSeconds = seconds % 60;
  if (hours > 0) return '${hours}s ${minutes}dk';
  if (minutes > 0) return '${minutes}dk ${remainingSeconds}sn';
  return '${remainingSeconds}sn';
}

String _date(DateTime date) {
  return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}
