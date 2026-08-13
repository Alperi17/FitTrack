import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_filter.dart';
import 'package:fittrack/features/exercises/presentation/providers/exercise_providers.dart';
import 'package:fittrack/features/exercises/presentation/screens/exercise_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExerciseCatalogContent extends ConsumerStatefulWidget {
  const ExerciseCatalogContent({
    super.key,
    required this.onExerciseTap,
    this.selectionLabel,
  });

  final ValueChanged<ExerciseCatalogItem> onExerciseTap;
  final String? selectionLabel;

  @override
  ConsumerState<ExerciseCatalogContent> createState() =>
      _ExerciseCatalogContentState();
}

class _ExerciseCatalogContentState
    extends ConsumerState<ExerciseCatalogContent> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_refreshSearchDecoration);
  }

  void _refreshSearchDecoration() => setState(() {});

  @override
  void dispose() {
    _searchController.removeListener(_refreshSearchDecoration);
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(exerciseCatalogProvider);
    final filtered = ref.watch(filteredExercisesProvider);
    final filter = ref.watch(exerciseFilterProvider);

    return catalog.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => AppErrorView(
        message: 'Egzersiz kataloğu yüklenemedi.',
        onRetry: () => ref.invalidate(exerciseCatalogProvider),
      ),
      data: (allExercises) {
        final muscleGroups = _sortedUnique(
          allExercises.expand((exercise) => exercise.muscleGroups),
        );
        final equipment = _sortedUnique(
          allExercises.map((exercise) => exercise.equipment),
        );
        final types = _sortedUnique(
          allExercises.map((exercise) => exercise.exerciseType),
        );
        final results = filtered.value ?? const <ExerciseCatalogItem>[];

        return RefreshIndicator(
          onRefresh: () => ref.refresh(exerciseCatalogProvider.future),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: ref.read(exerciseFilterProvider.notifier).search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Egzersiz, kas grubu veya ekipman ara',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Aramayı temizle',
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(exerciseFilterProvider.notifier)
                                    .clearSearch();
                              },
                              icon: const Icon(Icons.clear),
                            ),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _FilterBar(
                  filter: filter,
                  muscleGroups: muscleGroups,
                  equipment: equipment,
                  types: types,
                  onClear: () {
                    _searchController.clear();
                    ref.read(exerciseFilterProvider.notifier).clear();
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                  child: Text(
                    '${results.length} egzersiz bulundu',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (results.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyCatalog(hasFilters: filter.hasFilters),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  sliver: SliverList.separated(
                    itemCount: results.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) => _ExerciseCard(
                      exercise: results[index],
                      selectionLabel: widget.selectionLabel,
                      onTap: () => widget.onExerciseTap(results[index]),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar({
    required this.filter,
    required this.muscleGroups,
    required this.equipment,
    required this.types,
    required this.onClear,
  });

  final ExerciseFilter filter;
  final List<String> muscleGroups;
  final List<String> equipment;
  final List<String> types;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 52,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          _FilterMenu(
            label: filter.muscleGroup ?? 'Kas grubu',
            icon: Icons.accessibility_new,
            selected: filter.muscleGroup != null,
            values: muscleGroups,
            displayLabel: (value) => value,
            onSelected: ref
                .read(exerciseFilterProvider.notifier)
                .selectMuscleGroup,
          ),
          const SizedBox(width: 8),
          _FilterMenu(
            label: filter.equipment ?? 'Ekipman',
            icon: Icons.fitness_center,
            selected: filter.equipment != null,
            values: equipment,
            displayLabel: (value) => value,
            onSelected: ref
                .read(exerciseFilterProvider.notifier)
                .selectEquipment,
          ),
          const SizedBox(width: 8),
          _FilterMenu(
            label: filter.exerciseType == null
                ? 'Tür'
                : exerciseTypeLabel(filter.exerciseType!),
            icon: Icons.category_outlined,
            selected: filter.exerciseType != null,
            values: types,
            displayLabel: exerciseTypeLabel,
            onSelected: ref
                .read(exerciseFilterProvider.notifier)
                .selectExerciseType,
          ),
          if (filter.hasFilters) ...[
            const SizedBox(width: 8),
            ActionChip(
              avatar: const Icon(Icons.filter_alt_off, size: 18),
              label: const Text('Temizle'),
              onPressed: onClear,
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterMenu extends StatelessWidget {
  const _FilterMenu({
    required this.label,
    required this.icon,
    required this.selected,
    required this.values,
    required this.displayLabel,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final List<String> values;
  final String Function(String) displayLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return MenuAnchor(
      builder: (context, controller, child) => FilterChip(
        selected: selected,
        avatar: Icon(icon, size: 18),
        label: Text(label),
        onSelected: (_) =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
      menuChildren: [
        MenuItemButton(
          onPressed: () => onSelected(null),
          child: const Text('Tümü'),
        ),
        for (final value in values)
          MenuItemButton(
            onPressed: () => onSelected(value),
            child: Text(displayLabel(value)),
          ),
      ],
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onTap,
    this.selectionLabel,
  });

  final ExerciseCatalogItem exercise;
  final VoidCallback onTap;
  final String? selectionLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.fitness_center),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exercise.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${exercise.primaryMuscleGroup} · ${exercise.equipment}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      exerciseTypeLabel(exercise.exerciseType),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              selectionLabel == null
                  ? const Icon(Icons.chevron_right)
                  : Text(
                      selectionLabel!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({required this.hasFilters});

  final bool hasFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 42),
            const SizedBox(height: 12),
            const Text(
              'Egzersiz bulunamadı',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              hasFilters
                  ? 'Filtreleri temizlemeyi veya farklı bir arama yapmayı deneyin.'
                  : 'Katalogda henüz aktif egzersiz bulunmuyor.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

List<String> _sortedUnique(Iterable<String> values) {
  final result = values.toSet().toList();
  result.sort((first, second) => first.compareTo(second));
  return result;
}
