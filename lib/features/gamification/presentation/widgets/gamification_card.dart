import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GamificationCard extends ConsumerWidget {
  const GamificationCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gamification = ref.watch(gamificationSummaryProvider);
    return gamification.when(
      loading: () => const _CardShell(
        key: Key('gamification-loading'),
        child: LinearProgressIndicator(),
      ),
      error: (error, stackTrace) => _CardShell(
        key: const Key('gamification-error'),
        child: Row(
          children: [
            const Expanded(child: Text('Başarı bilgileri yüklenemedi.')),
            IconButton(
              key: const Key('retry-gamification'),
              tooltip: 'Tekrar dene',
              onPressed: () => ref.invalidate(gamificationSummaryProvider),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
      data: (data) => _GamificationContent(data: data),
    );
  }
}

class _GamificationContent extends StatelessWidget {
  const _GamificationContent({required this.data});

  final GamificationSummary data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return _CardShell(
      key: const Key('gamification-data'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Seviye ${data.level}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(Icons.local_fire_department_outlined, size: 20),
              const SizedBox(width: 4),
              Text('${data.weeklyStreak} hafta'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text('${data.totalXp} XP')),
              Text('${data.currentLevelXp}/${data.nextLevelXp} XP'),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            key: const Key('level-progress'),
            value: data.currentLevelXp / data.nextLevelXp,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Başarımlar',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              Text('${data.unlockedAchievementCount}/5'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: data.achievements
                .map((achievement) {
                  final unlocked = achievement.isUnlocked;
                  return Tooltip(
                    message: achievement.type.label,
                    child: Semantics(
                      label:
                          '${achievement.type.label}, ${unlocked ? 'kazanıldı' : 'kilitli'}',
                      child: Container(
                        key: Key('achievement-${achievement.type.name}'),
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: unlocked
                              ? colors.tertiaryContainer
                              : colors.surfaceContainerHighest,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          unlocked
                              ? _icon(achievement.type)
                              : Icons.lock_outline,
                          size: 20,
                          color: unlocked
                              ? colors.onTertiaryContainer
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ],
      ),
    );
  }

  IconData _icon(AchievementType type) => switch (type) {
    AchievementType.firstStep => Icons.flag_outlined,
    AchievementType.consistency => Icons.local_fire_department_outlined,
    AchievementType.nutritionTracker => Icons.restaurant_outlined,
    AchievementType.hydrationRoutine => Icons.water_drop_outlined,
    AchievementType.bodyAnalyst => Icons.straighten_outlined,
  };
}

class _CardShell extends StatelessWidget {
  const _CardShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}
