class NotificationTime {
  const NotificationTime({required this.hour, required this.minute})
    : assert(hour >= 0 && hour <= 23),
      assert(minute >= 0 && minute <= 59);

  factory NotificationTime.parse(String value) {
    final match = RegExp(
      r'^(\d{2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$',
    ).firstMatch(value);
    if (match == null) {
      throw FormatException('Geçersiz bildirim saati: $value');
    }
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) {
      throw FormatException('Geçersiz bildirim saati: $value');
    }
    return NotificationTime(hour: hour, minute: minute);
  }

  final int hour;
  final int minute;

  String toDatabaseValue() =>
      '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}:00';

  String format() =>
      '${hour.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')}';

  @override
  bool operator ==(Object other) =>
      other is NotificationTime && hour == other.hour && minute == other.minute;

  @override
  int get hashCode => Object.hash(hour, minute);
}

class NotificationPreferences {
  const NotificationPreferences({
    required this.workoutReminderEnabled,
    required this.workoutReminderTime,
    required this.mealReminderEnabled,
    required this.mealReminderTime,
    required this.dailyCalorieReminderEnabled,
    required this.dailyCalorieReminderTime,
  });

  final bool workoutReminderEnabled;
  final NotificationTime workoutReminderTime;
  final bool mealReminderEnabled;
  final NotificationTime mealReminderTime;
  final bool dailyCalorieReminderEnabled;
  final NotificationTime dailyCalorieReminderTime;

  NotificationPreferences copyWith({
    bool? workoutReminderEnabled,
    NotificationTime? workoutReminderTime,
    bool? mealReminderEnabled,
    NotificationTime? mealReminderTime,
    bool? dailyCalorieReminderEnabled,
    NotificationTime? dailyCalorieReminderTime,
  }) {
    return NotificationPreferences(
      workoutReminderEnabled:
          workoutReminderEnabled ?? this.workoutReminderEnabled,
      workoutReminderTime: workoutReminderTime ?? this.workoutReminderTime,
      mealReminderEnabled: mealReminderEnabled ?? this.mealReminderEnabled,
      mealReminderTime: mealReminderTime ?? this.mealReminderTime,
      dailyCalorieReminderEnabled:
          dailyCalorieReminderEnabled ?? this.dailyCalorieReminderEnabled,
      dailyCalorieReminderTime:
          dailyCalorieReminderTime ?? this.dailyCalorieReminderTime,
    );
  }
}
