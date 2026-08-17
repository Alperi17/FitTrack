abstract final class ProfileLabels {
  static const genders = {
    'male': 'Erkek',
    'female': 'Kadın',
    'prefer_not_to_say': 'Belirtmek istemiyorum',
  };

  static const goals = {
    'weight_loss': 'Kilo vermek',
    'weight_maintenance': 'Kiloyu korumak',
    'muscle_gain': 'Kas kazanmak',
    'strength_gain': 'Güçlenmek',
    'general_fitness': 'Genel fitness',
  };

  static const trainingLevels = {
    'beginner': 'Başlangıç',
    'intermediate': 'Orta',
    'advanced': 'İleri',
  };

  static const activityLevels = {
    'sedentary': 'Hareketsiz',
    'lightly_active': 'Hafif hareketli',
    'moderately_active': 'Orta hareketli',
    'very_active': 'Çok hareketli',
    'extra_active': 'Ekstra hareketli',
  };

  static String gender(String? value) => genders[value] ?? 'Belirtilmedi';
  static String goal(String? value) => goals[value] ?? 'Belirtilmedi';
  static String trainingLevel(String? value) =>
      trainingLevels[value] ?? 'Belirtilmedi';
  static String activityLevel(String? value) =>
      activityLevels[value] ?? 'Belirtilmedi';
}
