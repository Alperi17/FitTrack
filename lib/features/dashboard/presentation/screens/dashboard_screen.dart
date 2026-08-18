import 'dart:math' as math;

import 'package:fittrack/app/router/app_router.dart';
import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/ai_coach/presentation/screens/ai_coach_screen.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/presentation/controllers/water_controller.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/exercises/presentation/screens/exercise_catalog_screen.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:fittrack/features/gamification/presentation/widgets/gamification_card.dart';
import 'package:fittrack/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:fittrack/features/workouts/presentation/controllers/workout_controller.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(waterControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Su kaydı eklenemedi.')));
      }
    });
    ref.listen(workoutControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Antrenman başlatılamadı. Tekrar dene.'),
          ),
        );
      }
    });
    final summary = ref.watch(dashboardSummaryProvider);

    return summary.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => AppErrorView(
        message: 'Günlük özet yüklenemedi.',
        onRetry: () => ref.invalidate(dashboardSummaryProvider),
      ),
      data: (data) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardSummaryProvider);
          ref.invalidate(gamificationSummaryProvider);
          await ref.read(dashboardSummaryProvider.future);
          try {
            await ref.read(gamificationSummaryProvider.future);
          } on Object {
            // The optional card must not make Dashboard refresh fail.
          }
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _DashboardHeader(data: data)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              sliver: SliverList.list(
                children: [
                  _CalorieOverview(data: data),
                  const SizedBox(height: 20),
                  Text(
                    'Makro dengesi',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _MacroOverview(data: data),
                  const SizedBox(height: 20),
                  _WaterOverview(data: data),
                  const SizedBox(height: 12),
                  _WorkoutOverview(data: data),
                  const SizedBox(height: 12),
                  const GamificationCard(),
                  const SizedBox(height: 12),
                  _ProgressOverview(data: data),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.data});

  final DashboardSummary data;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    const weekdays = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Merhaba, ${data.displayName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${weekdays[now.weekday - 1]}, bugün hedeflerine yaklaş.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          IconButton.filledTonal(
            tooltip: 'AI Coach',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const AiCoachScreen(),
              ),
            ),
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Egzersiz kataloğu',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const ExerciseCatalogScreen(),
              ),
            ),
            icon: const Icon(Icons.menu_book_outlined),
          ),
          const SizedBox(width: 8),
          IconButton.filledTonal(
            tooltip: 'Bildirimler',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => const NotificationsScreen(),
              ),
            ),
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
    );
  }
}

class _CalorieOverview extends StatelessWidget {
  const _CalorieOverview({required this.data});

  final DashboardSummary data;

  @override
  Widget build(BuildContext context) {
    final remaining = math.max(
      0,
      data.calorieTarget - data.consumedCalories.round(),
    );
    final progress = _progress(data.consumedCalories, data.calorieTarget);
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.square(
                  dimension: 108,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: colors.surface.withValues(alpha: 0.65),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${data.consumedCalories.round()}',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const Text('kcal alındı'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Günlük kalori',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '$remaining',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'kcal kaldı',
                  style: TextStyle(color: colors.onPrimaryContainer),
                ),
                const SizedBox(height: 8),
                Text('Hedef ${data.calorieTarget} kcal'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroOverview extends StatelessWidget {
  const _MacroOverview({required this.data});

  final DashboardSummary data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _sectionDecoration(context),
      child: Column(
        children: [
          _MacroRow(
            label: 'Protein',
            consumed: data.consumedProtein,
            target: data.proteinTarget,
            color: const Color(0xFF16856B),
          ),
          const SizedBox(height: 16),
          _MacroRow(
            label: 'Karbonhidrat',
            consumed: data.consumedCarbohydrate,
            target: data.carbohydrateTarget,
            color: const Color(0xFFE3A522),
          ),
          const SizedBox(height: 16),
          _MacroRow(
            label: 'Yağ',
            consumed: data.consumedFat,
            target: data.fatTarget,
            color: const Color(0xFFD45B57),
          ),
        ],
      ),
    );
  }
}

class _MacroRow extends StatelessWidget {
  const _MacroRow({
    required this.label,
    required this.consumed,
    required this.target,
    required this.color,
  });

  final String label;
  final double consumed;
  final double target;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text('${consumed.round()} / ${target.round()} g'),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            minHeight: 8,
            value: _progress(consumed, target),
            color: color,
            backgroundColor: color.withValues(alpha: 0.16),
          ),
        ),
      ],
    );
  }
}

class _WaterOverview extends ConsumerWidget {
  const _WaterOverview({required this.data});

  final DashboardSummary data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(waterControllerProvider);
    return _DashboardTile(
      icon: Icons.water_drop_outlined,
      iconColor: const Color(0xFF287DB5),
      title: 'Su tüketimi',
      subtitle:
          '${(data.consumedWaterMl / 1000).toStringAsFixed(1)} / ${(data.waterTargetMl / 1000).toStringAsFixed(1)} L',
      trailing: IconButton.filledTonal(
        tooltip: '250 ml su ekle',
        onPressed: controller.isLoading
            ? null
            : () => ref.read(waterControllerProvider.notifier).add(250),
        icon: controller.isLoading
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add),
      ),
      progress: _progress(data.consumedWaterMl, data.waterTargetMl),
      progressColor: const Color(0xFF287DB5),
    );
  }
}

class _WorkoutOverview extends ConsumerWidget {
  const _WorkoutOverview({required this.data});

  final DashboardSummary data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeWorkout = ref.watch(activeWorkoutProvider);
    final action = ref.watch(workoutControllerProvider);
    return activeWorkout.when(
      loading: () => _tile(
        title: data.todayWorkoutTitle ?? 'Bugünkü antrenman',
        subtitle: 'Aktif antrenman kontrol ediliyor.',
        trailing: const SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (error, stackTrace) => _tile(
        title: data.todayWorkoutTitle ?? 'Bugünkü antrenman',
        subtitle: 'Aktif antrenman durumu yüklenemedi.',
        trailing: IconButton(
          key: const Key('retry-active-workout'),
          tooltip: 'Tekrar dene',
          onPressed: () => ref.invalidate(activeWorkoutProvider),
          icon: const Icon(Icons.refresh),
        ),
      ),
      data: (workout) {
        if (workout != null) {
          return _tile(
            title: workout.dayName,
            subtitle:
                '${workout.completedSetCount}/${workout.totalSetCount} set tamamlandı',
            trailing: const Icon(Icons.play_circle_outline),
            action: FilledButton.icon(
              key: const Key('resume-workout'),
              onPressed: action.isLoading
                  ? null
                  : () => context.push(AppRoutes.workout(workout.id)),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Antrenmana devam et'),
            ),
          );
        }
        final programDayId = data.todayWorkoutProgramDayId;
        if (programDayId != null) {
          return _tile(
            title: data.todayWorkoutTitle ?? 'Bugünkü antrenman',
            subtitle: '${data.todayWorkoutExerciseCount} egzersiz planlandı',
            trailing: const Icon(Icons.fitness_center),
            action: FilledButton.icon(
              key: const Key('start-workout'),
              onPressed: action.isLoading
                  ? null
                  : () => _startWorkout(context, ref, programDayId),
              icon: action.isLoading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.play_arrow),
              label: const Text('Antrenmanı başlat'),
            ),
          );
        }
        return _tile(
          title: 'Bugün dinlenme günü',
          subtitle: 'Programında bugüne atanmış antrenman yok.',
          trailing: const Icon(Icons.self_improvement),
        );
      },
    );
  }

  Widget _tile({
    required String title,
    required String subtitle,
    required Widget trailing,
    Widget? action,
  }) {
    return _DashboardTile(
      icon: Icons.fitness_center,
      iconColor: const Color(0xFFE05A33),
      title: title,
      subtitle: subtitle,
      trailing: trailing,
      action: action,
    );
  }

  Future<void> _startWorkout(
    BuildContext context,
    WidgetRef ref,
    String programDayId,
  ) async {
    final sessionId = await ref
        .read(workoutControllerProvider.notifier)
        .startWorkout(programDayId);
    if (sessionId != null && context.mounted) {
      context.push(AppRoutes.workout(sessionId));
    }
  }
}

class _ProgressOverview extends StatelessWidget {
  const _ProgressOverview({required this.data});

  final DashboardSummary data;

  @override
  Widget build(BuildContext context) {
    final weight = data.currentWeightKg == null
        ? 'Kayıt yok'
        : '${data.currentWeightKg!.toStringAsFixed(1)} kg';
    final target = data.targetWeightKg == null
        ? 'Hedef yok'
        : '${data.targetWeightKg!.toStringAsFixed(1)} kg hedef';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _sectionDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Kısa ilerleme özeti',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ProgressMetric(
                  label: 'Güncel kilo',
                  value: weight,
                  icon: Icons.monitor_weight_outlined,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProgressMetric(
                  label: target,
                  value: '${data.completedWorkoutsThisWeek}',
                  suffix: ' antrenman',
                  icon: Icons.calendar_month_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressMetric extends StatelessWidget {
  const _ProgressMetric({
    required this.label,
    required this.value,
    required this.icon,
    this.suffix = '',
  });

  final String label;
  final String value;
  final String suffix;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$value$suffix',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.action,
    this.progress,
    this.progressColor,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget trailing;
  final Widget? action;
  final double? progress;
  final Color? progressColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _sectionDecoration(context),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              trailing,
            ],
          ),
          if (action != null) ...[
            const SizedBox(height: 14),
            SizedBox(width: double.infinity, child: action),
          ],
          if (progress != null) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 7,
                value: progress,
                color: progressColor,
                backgroundColor: progressColor?.withValues(alpha: 0.15),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

BoxDecoration _sectionDecoration(BuildContext context) {
  return BoxDecoration(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    borderRadius: BorderRadius.circular(8),
    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
  );
}

double _progress(num value, num target) {
  if (target <= 0) return 0;
  return (value / target).clamp(0, 1).toDouble();
}
