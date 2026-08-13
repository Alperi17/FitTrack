import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/programs/domain/models/program_catalog_filter.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgramCatalogContent extends ConsumerStatefulWidget {
  const ProgramCatalogContent({super.key, required this.onProgramTap});

  final ValueChanged<TrainingProgram> onProgramTap;

  @override
  ConsumerState<ProgramCatalogContent> createState() =>
      _ProgramCatalogContentState();
}

class _ProgramCatalogContentState extends ConsumerState<ProgramCatalogContent> {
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
    final catalog = ref.watch(programCatalogProvider);
    final filtered = ref.watch(filteredProgramCatalogProvider);
    final filter = ref.watch(programCatalogFilterProvider);

    return catalog.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => AppErrorView(
        message: 'Programlar yüklenemedi.',
        onRetry: () => ref.invalidate(programCatalogProvider),
      ),
      data: (allPrograms) {
        final dayOptions =
            allPrograms.map((program) => program.daysPerWeek).toSet().toList()
              ..sort();
        final splitOptions = <String, String>{
          for (final program in allPrograms)
            program.splitType: program.splitLabel,
        };
        final results = filtered.value ?? const <TrainingProgram>[];

        return RefreshIndicator(
          onRefresh: () => ref.refresh(programCatalogProvider.future),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: ref
                        .read(programCatalogFilterProvider.notifier)
                        .search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Program adı, açıklama veya split ara',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Aramayı temizle',
                              onPressed: () {
                                _searchController.clear();
                                ref
                                    .read(programCatalogFilterProvider.notifier)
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
                child: _ProgramFilterBar(
                  filter: filter,
                  dayOptions: dayOptions,
                  splitOptions: splitOptions,
                  onClear: () {
                    _searchController.clear();
                    ref.read(programCatalogFilterProvider.notifier).clear();
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                  child: Text(
                    '${results.length} program bulundu',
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
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                  sliver: SliverList.separated(
                    itemCount: results.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, index) => _ProgramCatalogCard(
                      program: results[index],
                      onTap: () => widget.onProgramTap(results[index]),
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

class _ProgramFilterBar extends ConsumerWidget {
  const _ProgramFilterBar({
    required this.filter,
    required this.dayOptions,
    required this.splitOptions,
    required this.onClear,
  });

  final ProgramCatalogFilter filter;
  final List<int> dayOptions;
  final Map<String, String> splitOptions;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(programCatalogFilterProvider.notifier);
    return SizedBox(
      height: 52,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: [
          ChoiceChip(
            label: const Text('Tümü'),
            selected: filter.daysPerWeek == null,
            onSelected: (_) => controller.selectDaysPerWeek(null),
          ),
          for (final days in dayOptions) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              label: Text('$days Gün'),
              selected: filter.daysPerWeek == days,
              onSelected: (_) => controller.selectDaysPerWeek(days),
            ),
          ],
          const SizedBox(width: 8),
          PopupMenuButton<String>(
            tooltip: 'Program türünü filtrele',
            initialValue: filter.splitType,
            onSelected: (value) =>
                controller.selectSplitType(value.isEmpty ? null : value),
            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: '',
                child: Text('Tüm splitler'),
              ),
              ...splitOptions.entries.map(
                (entry) => PopupMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
              ),
            ],
            child: Chip(
              avatar: const Icon(Icons.tune, size: 18),
              label: Text(
                filter.splitType == null
                    ? 'Program türü'
                    : splitOptions[filter.splitType] ?? filter.splitType!,
              ),
              deleteIcon: filter.splitType == null
                  ? const Icon(Icons.arrow_drop_down, size: 18)
                  : const Icon(Icons.close, size: 18),
              onDeleted: filter.splitType == null
                  ? null
                  : () => controller.selectSplitType(null),
            ),
          ),
          if (filter.hasFilters) ...[
            const SizedBox(width: 8),
            IconButton(
              tooltip: 'Filtreleri temizle',
              onPressed: onClear,
              icon: const Icon(Icons.filter_alt_off_outlined),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgramCatalogCard extends StatelessWidget {
  const _ProgramCatalogCard({required this.program, required this.onTap});

  final TrainingProgram program;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final accent = _goalColor(program.goal, colors);
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(_goalIcon(program.goal), color: accent),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (program.isRecommended)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              'SANA ÖNERİLEN',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                        Text(
                          program.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          program.splitLabel,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: colors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                program.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 8,
                children: [
                  _InfoLabel(
                    icon: Icons.calendar_view_week_outlined,
                    text: '${program.daysPerWeek} gün/hafta',
                  ),
                  _InfoLabel(
                    icon: Icons.signal_cellular_alt,
                    text: _levelLabel(program.level),
                  ),
                  _InfoLabel(
                    icon: Icons.fitness_center,
                    text: '${program.exerciseCount} egzersiz',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoLabel extends StatelessWidget {
  const _InfoLabel({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17),
        const SizedBox(width: 5),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _EmptyCatalog extends StatelessWidget {
  const _EmptyCatalog({required this.hasFilters});

  final bool hasFilters;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 40, 28, 120),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off_outlined,
            size: 52,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 14),
          Text(
            'Program bulunamadı',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            hasFilters
                ? 'Filtreleri temizlemeyi veya farklı bir arama yapmayı deneyin.'
                : 'Henüz yayınlanmış bir program bulunmuyor.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

String _levelLabel(String value) => switch (value) {
  'beginner' => 'Başlangıç',
  'intermediate' => 'Orta',
  'advanced' => 'İleri',
  _ => value,
};

Color _goalColor(String goal, ColorScheme colors) => switch (goal) {
  'weight_loss' => colors.tertiary,
  'strength_gain' => colors.secondary,
  'muscle_gain' => colors.primary,
  _ => colors.primary,
};

IconData _goalIcon(String goal) => switch (goal) {
  'weight_loss' => Icons.local_fire_department_outlined,
  'strength_gain' => Icons.bolt_outlined,
  'muscle_gain' => Icons.fitness_center,
  _ => Icons.directions_run,
};
