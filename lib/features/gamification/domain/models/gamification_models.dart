enum AchievementType {
  firstStep,
  consistency,
  nutritionTracker,
  hydrationRoutine,
  bodyAnalyst,
}

const achievementLabels = <AchievementType, String>{
  AchievementType.firstStep: 'İlk Adım',
  AchievementType.consistency: 'İstikrar',
  AchievementType.nutritionTracker: 'Beslenme Takipçisi',
  AchievementType.hydrationRoutine: 'Hidrasyon Rutini',
  AchievementType.bodyAnalyst: 'Vücut Analisti',
};

extension AchievementTypeLabel on AchievementType {
  String get label => achievementLabels[this]!;
}

class Achievement {
  const Achievement({required this.type, required this.isUnlocked});

  final AchievementType type;
  final bool isUnlocked;
}

class GamificationLevel {
  const GamificationLevel({
    required this.level,
    required this.currentLevelXp,
    required this.nextLevelXp,
  });

  final int level;
  final int currentLevelXp;
  final int nextLevelXp;
}

class WaterEntrySnapshot {
  const WaterEntrySnapshot({required this.date, required this.amountMl});

  final DateTime date;
  final int amountMl;
}

class GamificationSummary {
  const GamificationSummary({
    required this.totalXp,
    required this.level,
    required this.currentLevelXp,
    required this.nextLevelXp,
    required this.weeklyStreak,
    required this.achievements,
  });

  final int totalXp;
  final int level;
  final int currentLevelXp;
  final int nextLevelXp;
  final int weeklyStreak;
  final List<Achievement> achievements;

  int get unlockedAchievementCount =>
      achievements.where((achievement) => achievement.isUnlocked).length;
}
