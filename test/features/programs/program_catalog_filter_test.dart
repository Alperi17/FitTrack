import 'package:fittrack/features/programs/domain/models/program_catalog_filter.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('3, 4, 5 ve 6 günlük programları gün sayısına göre filtreler', () {
    final programs = [
      _program('Full Body', 3, 'full_body'),
      _program('Upper Lower', 4, 'upper_lower'),
      _program('PPL Upper Lower', 5, 'hybrid'),
      _program('PPL Çift Döngü', 6, 'push_pull_legs'),
    ];

    for (final days in [3, 4, 5, 6]) {
      final result = filterPrograms(
        programs,
        ProgramCatalogFilter(daysPerWeek: days),
      );
      expect(result.single.daysPerWeek, days);
    }
  });

  test('gün ve split filtrelerini AND mantığıyla uygular', () {
    final programs = [
      _program('Upper Lower 4', 4, 'upper_lower'),
      _program('Upper Lower 5', 5, 'upper_lower'),
      _program('Hibrit 5', 5, 'hybrid'),
    ];

    final result = filterPrograms(
      programs,
      const ProgramCatalogFilter(daysPerWeek: 5, splitType: 'upper_lower'),
    );

    expect(result.single.title, 'Upper Lower 5');
  });

  test('ad, açıklama ve split üzerinde Türkçe uyumlu arama yapar', () {
    final programs = [
      _program(
        'Bölgesel Hipertrofi',
        5,
        'body_part',
        description: 'İleri düzey kas gelişimi',
      ),
      _program('Başlangıç Full Body', 3, 'full_body'),
      _program('Push Pull Legs', 6, 'push_pull_legs'),
    ];

    expect(
      filterPrograms(
        programs,
        const ProgramCatalogFilter(searchQuery: 'BOLGESEL'),
      ).single.title,
      'Bölgesel Hipertrofi',
    );
    expect(
      filterPrograms(
        programs,
        const ProgramCatalogFilter(searchQuery: 'full body'),
      ).single.daysPerWeek,
      3,
    );
    expect(
      filterPrograms(
        programs,
        const ProgramCatalogFilter(searchQuery: 'push'),
      ).single.daysPerWeek,
      6,
    );
  });
}

TrainingProgram _program(
  String title,
  int days,
  String splitType, {
  String description = 'Program açıklaması',
}) {
  return TrainingProgram(
    id: '$title-$days',
    title: title,
    description: description,
    goal: 'muscle_gain',
    level: 'intermediate',
    daysPerWeek: days,
    splitType: splitType,
    equipment: const ['Dumbbell'],
    days: const [],
  );
}
