import 'package:fittrack/features/programs/domain/models/training_program.dart';

class ProgramCatalogFilter {
  const ProgramCatalogFilter({
    this.searchQuery = '',
    this.daysPerWeek,
    this.splitType,
  });

  final String searchQuery;
  final int? daysPerWeek;
  final String? splitType;

  bool get hasFilters =>
      searchQuery.trim().isNotEmpty || daysPerWeek != null || splitType != null;

  ProgramCatalogFilter copyWith({
    String? searchQuery,
    int? daysPerWeek,
    String? splitType,
    bool clearDaysPerWeek = false,
    bool clearSplitType = false,
  }) {
    return ProgramCatalogFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      daysPerWeek: clearDaysPerWeek ? null : daysPerWeek ?? this.daysPerWeek,
      splitType: clearSplitType ? null : splitType ?? this.splitType,
    );
  }
}

List<TrainingProgram> filterPrograms(
  List<TrainingProgram> programs,
  ProgramCatalogFilter filter,
) {
  final query = normalizeProgramSearch(filter.searchQuery.trim());
  return programs
      .where((program) {
        final searchableText = normalizeProgramSearch(
          '${program.title} ${program.description} ${program.splitLabel} '
          '${program.goal} ${program.level}',
        );
        final matchesSearch = query.isEmpty || searchableText.contains(query);
        final matchesDays =
            filter.daysPerWeek == null ||
            program.daysPerWeek == filter.daysPerWeek;
        final matchesSplit =
            filter.splitType == null || program.splitType == filter.splitType;
        return matchesSearch && matchesDays && matchesSplit;
      })
      .toList(growable: false);
}

String normalizeProgramSearch(String value) {
  return value
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ı', 'i')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');
}
