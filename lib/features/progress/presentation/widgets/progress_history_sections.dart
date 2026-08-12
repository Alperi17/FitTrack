import 'dart:math' as math;

import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/presentation/screens/workout_history_detail_screen.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class WorkoutHistorySection extends StatelessWidget {
  const WorkoutHistorySection({required this.workouts, super.key});

  final List<WorkoutHistoryItem> workouts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          icon: Icons.history,
          title: 'Antrenman geçmişi',
          trailing: workouts.isEmpty ? null : '${workouts.length} antrenman',
        ),
        const SizedBox(height: 10),
        if (workouts.isEmpty)
          const _EmptySection(
            icon: Icons.fitness_center_outlined,
            message: 'Bu tarih aralığında tamamlanmış antrenman yok.',
          )
        else
          for (var index = 0; index < workouts.length; index++) ...[
            _WorkoutHistoryRow(workout: workouts[index]),
            if (index != workouts.length - 1) const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _WorkoutHistoryRow extends StatelessWidget {
  const _WorkoutHistoryRow({required this.workout});

  final WorkoutHistoryItem workout;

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
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => WorkoutHistoryDetailScreen(workout: workout),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.check,
                  color: colors.onPrimaryContainer,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _workoutSubtitle(workout),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_duration(workout.durationSeconds)}  •  '
                      '${workout.totalSetCount} set  •  '
                      '${workout.totalVolumeKg.toStringAsFixed(0)} kg hacim',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class PersonalRecordsSection extends StatelessWidget {
  const PersonalRecordsSection({required this.records, super.key});

  final List<PersonalRecordItem> records;

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<PersonalRecordItem>>{};
    for (final record in records) {
      grouped.putIfAbsent(record.exerciseName, () => []).add(record);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          icon: Icons.emoji_events_outlined,
          title: 'Kişisel rekorlar',
          trailing: records.isEmpty ? null : '${records.length} rekor',
        ),
        const SizedBox(height: 10),
        if (records.isEmpty)
          const _EmptySection(
            icon: Icons.emoji_events_outlined,
            message: 'Henüz kaydedilmiş kişisel rekor yok.',
          )
        else
          for (final entry in grouped.entries) ...[
            _RecordGroup(exerciseName: entry.key, records: entry.value),
            if (entry.key != grouped.keys.last) const SizedBox(height: 8),
          ],
      ],
    );
  }
}

class _RecordGroup extends StatelessWidget {
  const _RecordGroup({required this.exerciseName, required this.records});

  final String exerciseName;
  final List<PersonalRecordItem> records;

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
          Text(
            exerciseName,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final record in records)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_recordLabel(record.recordType)),
                        Text(
                          _date(record.achievedAt),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 76),
                    child: Text(
                      _recordValue(record),
                      maxLines: 1,
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class NutritionHistorySection extends StatelessWidget {
  const NutritionHistorySection({required this.summary, super.key});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final history = summary.nutritionHistory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(
          icon: Icons.monitor_heart_outlined,
          title: 'Beslenme geçmişi',
        ),
        const SizedBox(height: 10),
        if (history.isEmpty)
          const _EmptySection(
            icon: Icons.restaurant_outlined,
            message: 'Bu tarih aralığında beslenme kaydı yok.',
          )
        else ...[
          _NutritionSummary(summary: summary),
          const SizedBox(height: 10),
          _ChartPanel(
            title: 'Günlük kalori',
            subtitle: 'Yalnızca kayıt girilen günler',
            child: _CalorieChart(
              history: history,
              target: summary.dailyCalorieTarget,
            ),
          ),
          const SizedBox(height: 10),
          _ChartPanel(
            title: 'Makro dağılımı',
            subtitle: 'Protein, karbonhidrat ve yağ (g)',
            child: _MacroChart(history: history),
          ),
        ],
      ],
    );
  }
}

class _NutritionSummary extends StatelessWidget {
  const _NutritionSummary({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 20,
            runSpacing: 10,
            children: [
              _NutritionMetric(
                label: '${summary.nutritionLoggedDayCount} kayıtlı gün ort.',
                value: summary.averageCalories == null
                    ? 'Kayıt yok'
                    : '${summary.averageCalories!.round()} kcal',
              ),
              _NutritionMetric(
                label: 'Mevcut günlük hedef',
                value: summary.dailyCalorieTarget == null
                    ? 'Hedef yok'
                    : '${summary.dailyCalorieTarget} kcal',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Mevcut makro hedefleri',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _TargetLabel(label: 'Protein', value: summary.proteinTargetG),
              _TargetLabel(
                label: 'Karbonhidrat',
                value: summary.carbohydrateTargetG,
              ),
              _TargetLabel(label: 'Yağ', value: summary.fatTargetG),
            ],
          ),
        ],
      ),
    );
  }
}

class _NutritionMetric extends StatelessWidget {
  const _NutritionMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 138,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 3),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _TargetLabel extends StatelessWidget {
  const _TargetLabel({required this.label, required this.value});

  final String label;
  final double? value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label ${value == null ? "-" : "${value!.round()} g"}',
      style: Theme.of(context).textTheme.labelMedium,
    );
  }
}

class _ChartPanel extends StatelessWidget {
  const _ChartPanel({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          SizedBox(height: 190, child: child),
        ],
      ),
    );
  }
}

class _CalorieChart extends StatelessWidget {
  const _CalorieChart({required this.history, required this.target});

  final List<DailyNutritionTotal> history;
  final int? target;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final highest = history.map((day) => day.calories).reduce(math.max);
    final maxY = math.max(highest, (target ?? 0).toDouble()) * 1.2;
    final labelInterval = math.max(1, (history.length - 1) ~/ 3).toDouble();
    return BarChart(
      BarChartData(
        minY: 0,
        maxY: math.max(100, maxY),
        alignment: BarChartAlignment.spaceAround,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(drawVerticalLine: false),
        barTouchData: BarTouchData(enabled: true),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) => Text(
                value.round().toString(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: labelInterval,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= history.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _shortDate(history[index].date),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        extraLinesData: target == null
            ? const ExtraLinesData()
            : ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: target!.toDouble(),
                    color: colors.secondary,
                    strokeWidth: 2,
                    dashArray: [5, 4],
                  ),
                ],
              ),
        barGroups: [
          for (var index = 0; index < history.length; index++)
            BarChartGroupData(
              x: index,
              barRods: [
                BarChartRodData(
                  toY: history[index].calories,
                  color: colors.primary,
                  width: history.length > 14 ? 7 : 14,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(3),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _MacroChart extends StatelessWidget {
  const _MacroChart({required this.history});

  final List<DailyNutritionTotal> history;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final maxValue = history
        .expand((day) => [day.proteinG, day.carbohydrateG, day.fatG])
        .fold<double>(0, math.max);
    final maxX = math.max(1, history.length - 1).toDouble();
    final labelInterval = math.max(1, (history.length - 1) ~/ 3).toDouble();
    return Column(
      children: [
        Wrap(
          spacing: 14,
          children: [
            _Legend(color: colors.primary, label: 'Protein'),
            _Legend(color: colors.secondary, label: 'Karbonhidrat'),
            _Legend(color: colors.tertiary, label: 'Yağ'),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: LineChart(
            LineChartData(
              minX: 0,
              maxX: maxX,
              minY: 0,
              maxY: math.max(10, maxValue * 1.2),
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(drawVerticalLine: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) => Text(
                      value.round().toString(),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    interval: labelInterval,
                    getTitlesWidget: (value, meta) {
                      final index = value.round();
                      if (index < 0 || index >= history.length) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          _shortDate(history[index].date),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                _macroLine(history.map((day) => day.proteinG), colors.primary),
                _macroLine(
                  history.map((day) => day.carbohydrateG),
                  colors.secondary,
                ),
                _macroLine(history.map((day) => day.fatG), colors.tertiary),
              ],
            ),
          ),
        ),
      ],
    );
  }

  LineChartBarData _macroLine(Iterable<double> values, Color color) {
    return LineChartBarData(
      spots: [
        for (final entry in values.indexed)
          FlSpot(entry.$1.toDouble(), entry.$2),
      ],
      isCurved: values.length > 2,
      color: color,
      barWidth: 2.5,
      dotData: FlDotData(show: values.length <= 10),
      belowBarData: BarAreaData(show: false),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title, this.trailing});

  final IconData icon;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        if (trailing case final value?)
          Text(value, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

String _recordLabel(String type) {
  return switch (type) {
    'max_weight' => 'Maksimum ağırlık',
    'max_reps' => 'Maksimum tekrar',
    'max_volume' => 'Maksimum hacim',
    'max_duration' => 'En uzun süre',
    'max_distance' => 'Maksimum mesafe',
    'fastest_time' => 'En hızlı süre',
    'longest_distance' => 'En uzun mesafe',
    _ => type.replaceAll('_', ' '),
  };
}

String _recordValue(PersonalRecordItem record) {
  return switch (record.unit) {
    'seconds' => _duration(record.value.round()),
    'reps' => '${_number(record.value)} tekrar',
    _ => '${_number(record.value)} ${record.unit}',
  };
}

String _workoutSubtitle(WorkoutHistoryItem workout) {
  return [
    ?workout.programName,
    ?workout.dayName,
    _date(workout.startedAt),
  ].join(' • ');
}

String _number(double value) {
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

String _duration(int seconds) {
  final hours = seconds ~/ 3600;
  final minutes = (seconds % 3600) ~/ 60;
  if (hours > 0) return '${hours}s ${minutes}dk';
  if (minutes > 0) return '${minutes}dk';
  return '${seconds % 60}sn';
}

String _date(DateTime date) {
  return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}

String _shortDate(DateTime date) {
  return '${date.day}.${date.month.toString().padLeft(2, '0')}';
}
