import 'dart:async';

import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/presentation/controllers/nutrition_action_controller.dart';
import 'package:fittrack/features/nutrition/presentation/providers/nutrition_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NutritionScreen extends ConsumerWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDate = ref.watch(nutritionDateProvider);
    final day = ref.watch(nutritionDayProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Beslenme',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              _DateSelector(
                date: selectedDate,
                onPrevious: () =>
                    ref.read(nutritionDateProvider.notifier).previousDay(),
                onNext: () =>
                    ref.read(nutritionDateProvider.notifier).nextDay(),
              ),
            ],
          ),
        ),
        Expanded(
          child: day.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) => AppErrorView(
              message: 'Beslenme kayıtları yüklenemedi.',
              onRetry: () => ref.invalidate(nutritionDayProvider),
            ),
            data: (data) => RefreshIndicator(
              onRefresh: () => ref.refresh(nutritionDayProvider.future),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
                children: [
                  _DailyNutritionSummary(day: data),
                  const SizedBox(height: 18),
                  ...data.meals.map(
                    (meal) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _MealSection(
                        meal: meal,
                        onAdd: () => _openFoodPicker(
                          context,
                          mealType: meal.type,
                          date: data.date,
                        ),
                        onEdit: (entry) => _editFoodEntry(context, entry),
                        onRepeat: (entry) => _repeatFoodEntry(
                          context,
                          ref,
                          entry: entry,
                          mealType: meal.type,
                          date: data.date,
                        ),
                        onDelete: (entry) =>
                            _deleteFoodEntry(context, ref, entry),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openFoodPicker(
    BuildContext context, {
    required MealType mealType,
    required DateTime date,
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => FoodPickerScreen(mealType: mealType, date: date),
      ),
    );
  }

  Future<void> _editFoodEntry(BuildContext context, FoodEntry entry) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => EditFoodEntryScreen(entry: entry),
      ),
    );
  }

  Future<void> _repeatFoodEntry(
    BuildContext context,
    WidgetRef ref, {
    required FoodEntry entry,
    required MealType mealType,
    required DateTime date,
  }) async {
    final repeated = await ref
        .read(nutritionActionControllerProvider.notifier)
        .repeatFoodEntry(
          RepeatFoodEntryInput(
            date: date,
            mealTypeId: mealType.id,
            entry: entry,
          ),
        );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          repeated
              ? '${entry.foodName} tekrar eklendi.'
              : 'Yiyecek tekrar eklenemedi.',
        ),
      ),
    );
  }

  Future<void> _deleteFoodEntry(
    BuildContext context,
    WidgetRef ref,
    FoodEntry entry,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kayıt silinsin mi?'),
        content: Text('${entry.foodName} bu öğünden kaldırılacak.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Sil'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final deleted = await ref
        .read(nutritionActionControllerProvider.notifier)
        .deleteFoodEntry(entry.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted ? 'Beslenme kaydı silindi.' : 'Kayıt silinemedi.',
        ),
      ),
    );
  }
}

class _DateSelector extends StatelessWidget {
  const _DateSelector({
    required this.date,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime date;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Önceki gün',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _relativeDateLabel(date),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  _fullDateLabel(date),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Sonraki gün',
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class _DailyNutritionSummary extends StatelessWidget {
  const _DailyNutritionSummary({required this.day});

  final NutritionDay day;

  @override
  Widget build(BuildContext context) {
    final totals = day.totals;
    final colors = Theme.of(context).colorScheme;
    final remaining = (day.targets.calories - totals.calories).clamp(
      0,
      day.targets.calories,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 88,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.square(
                      dimension: 84,
                      child: CircularProgressIndicator(
                        value: _progress(
                          totals.calories,
                          day.targets.calories.toDouble(),
                        ),
                        strokeWidth: 8,
                        strokeCap: StrokeCap.round,
                        backgroundColor: colors.surface.withValues(alpha: 0.65),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${totals.calories.round()}',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Text('kcal'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Günlük kalori',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${remaining.round()} kcal kaldı',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text('Hedef ${day.targets.calories} kcal'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _MacroProgress(
            label: 'Protein',
            value: totals.proteinG,
            target: day.targets.proteinG,
            color: const Color(0xFF16856B),
          ),
          const SizedBox(height: 12),
          _MacroProgress(
            label: 'Karbonhidrat',
            value: totals.carbohydrateG,
            target: day.targets.carbohydrateG,
            color: const Color(0xFFE3A522),
          ),
          const SizedBox(height: 12),
          _MacroProgress(
            label: 'Yağ',
            value: totals.fatG,
            target: day.targets.fatG,
            color: const Color(0xFFD45B57),
          ),
        ],
      ),
    );
  }
}

class _MacroProgress extends StatelessWidget {
  const _MacroProgress({
    required this.label,
    required this.value,
    required this.target,
    required this.color,
  });

  final String label;
  final double value;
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
            Text('${value.round()} / ${target.round()} g'),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            minHeight: 7,
            value: _progress(value, target),
            color: color,
            backgroundColor: color.withValues(alpha: 0.16),
          ),
        ),
      ],
    );
  }
}

class _MealSection extends StatelessWidget {
  const _MealSection({
    required this.meal,
    required this.onAdd,
    required this.onEdit,
    required this.onRepeat,
    required this.onDelete,
  });

  final NutritionMeal meal;
  final VoidCallback onAdd;
  final ValueChanged<FoodEntry> onEdit;
  final ValueChanged<FoodEntry> onRepeat;
  final ValueChanged<FoodEntry> onDelete;

  @override
  Widget build(BuildContext context) {
    final totals = meal.totals;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.type.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${totals.calories.round()} kcal',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: '${meal.type.name} öğününe yiyecek ekle',
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          if (meal.entries.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Henüz yiyecek eklenmedi.',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            ...meal.entries.map(
              (entry) => _FoodEntryRow(
                entry: entry,
                onEdit: () => onEdit(entry),
                onRepeat: () => onRepeat(entry),
                onDelete: () => onDelete(entry),
              ),
            ),
        ],
      ),
    );
  }
}

class _FoodEntryRow extends StatelessWidget {
  const _FoodEntryRow({
    required this.entry,
    required this.onEdit,
    required this.onRepeat,
    required this.onDelete,
  });

  final FoodEntry entry;
  final VoidCallback onEdit;
  final VoidCallback onRepeat;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.foodName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  '${_decimal(entry.quantity)} ${entry.unit} · '
                  'P ${entry.values.proteinG.toStringAsFixed(1)} · '
                  'K ${entry.values.carbohydrateG.toStringAsFixed(1)} · '
                  'Y ${entry.values.fatG.toStringAsFixed(1)} g',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.values.calories.round()} kcal',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              PopupMenuButton<_FoodEntryAction>(
                tooltip: 'Kayıt seçenekleri',
                onSelected: (action) {
                  switch (action) {
                    case _FoodEntryAction.edit:
                      onEdit();
                    case _FoodEntryAction.repeat:
                      onRepeat();
                    case _FoodEntryAction.delete:
                      onDelete();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _FoodEntryAction.edit,
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined),
                      title: Text('Düzenle'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: _FoodEntryAction.repeat,
                    child: ListTile(
                      leading: Icon(Icons.replay_outlined),
                      title: Text('Tekrar ekle'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                  PopupMenuItem(
                    value: _FoodEntryAction.delete,
                    child: ListTile(
                      leading: Icon(Icons.delete_outline),
                      title: Text('Sil'),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _FoodEntryAction { edit, repeat, delete }

enum _FoodFilter { all, favorites }

class FoodPickerScreen extends ConsumerStatefulWidget {
  const FoodPickerScreen({
    super.key,
    required this.mealType,
    required this.date,
  });

  final MealType mealType;
  final DateTime date;

  @override
  ConsumerState<FoodPickerScreen> createState() => _FoodPickerScreenState();
}

class _FoodPickerScreenState extends ConsumerState<FoodPickerScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  var _query = '';
  var _filter = _FoodFilter.all;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(foodCatalogProvider);
    final action = ref.watch(nutritionActionControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.mealType.name} · Yiyecek ekle'),
        actions: [
          IconButton(
            tooltip: 'Özel yiyecek oluştur',
            onPressed: action.isLoading ? null : _createCustomFood,
            icon: const Icon(Icons.add_box_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Yiyecek ara',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Aramayı temizle',
                            onPressed: _clearSearch,
                            icon: const Icon(Icons.clear),
                          ),
                  ),
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<_FoodFilter>(
                    segments: const [
                      ButtonSegment(
                        value: _FoodFilter.all,
                        icon: Icon(Icons.restaurant_menu),
                        label: Text('Tümü'),
                      ),
                      ButtonSegment(
                        value: _FoodFilter.favorites,
                        icon: Icon(Icons.favorite_outline),
                        label: Text('Favoriler'),
                      ),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (selection) {
                      setState(() => _filter = selection.first);
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: catalog.when(
              loading: () => const _FoodCatalogLoading(),
              error: (error, stackTrace) => AppErrorView(
                message: 'Yiyecek kataloğu yüklenemedi.',
                onRetry: () => ref.invalidate(foodCatalogProvider),
              ),
              data: (data) {
                final foods = _filteredFoods(data.foods);
                if (foods.isEmpty) {
                  return _EmptyFoodCatalog(message: _emptyMessage(data.foods));
                }
                return RefreshIndicator(
                  onRefresh: () => ref.refresh(foodCatalogProvider.future),
                  child: ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                    itemCount: foods.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final food = foods[index];
                      return _FoodCatalogTile(
                        food: food,
                        isBusy: action.isLoading,
                        onFavorite: () => _toggleFavorite(food),
                        onSelected: () => _selectFood(food),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) setState(() => _query = _normalizeFoodSearch(value));
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  List<FoodItem> _filteredFoods(List<FoodItem> foods) {
    return foods
        .where((food) {
          final matchesFilter = _filter == _FoodFilter.all || food.isFavorite;
          final searchable = _normalizeFoodSearch(
            '${food.name} ${food.brand ?? ''}',
          );
          return matchesFilter &&
              (_query.isEmpty || searchable.contains(_query));
        })
        .toList(growable: false);
  }

  String _emptyMessage(List<FoodItem> allFoods) {
    if (allFoods.isEmpty) return 'Henüz besin bulunmuyor.';
    if (_query.isNotEmpty) return 'Aradığın besin bulunamadı.';
    if (_filter == _FoodFilter.favorites) {
      return 'Henüz favori besinin yok.';
    }
    return 'Henüz besin bulunmuyor.';
  }

  Future<void> _toggleFavorite(FoodItem food) async {
    final updated = await ref
        .read(nutritionActionControllerProvider.notifier)
        .setFavorite(food.id, !food.isFavorite);
    if (!updated && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Favori güncellenemedi.')));
    }
  }

  Future<void> _selectFood(FoodItem food) async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => FoodAmountScreen(
          mealType: widget.mealType,
          date: widget.date,
          food: food,
        ),
      ),
    );
    if (added == true && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _createCustomFood() async {
    final food = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute<FoodItem>(
        builder: (context) => const CustomFoodScreen(),
      ),
    );
    if (food != null && mounted) await _selectFood(food);
  }
}

class _FoodCatalogTile extends StatelessWidget {
  const _FoodCatalogTile({
    required this.food,
    required this.isBusy,
    required this.onFavorite,
    required this.onSelected,
  });

  final FoodItem food;
  final bool isBusy;
  final VoidCallback onFavorite;
  final VoidCallback onSelected;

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
        onTap: isBusy ? null : onSelected,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_decimal(food.servingQuantity)} ${food.servingUnit}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${_decimal(food.calories)} kcal',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        _FoodMacroText(label: 'P', value: food.proteinG),
                        _FoodMacroText(label: 'K', value: food.carbohydrateG),
                        _FoodMacroText(label: 'Y', value: food.fatG),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: food.isFavorite ? 'Favoriden çıkar' : 'Favoriye ekle',
                onPressed: isBusy ? null : onFavorite,
                icon: Icon(
                  food.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: food.isFavorite ? const Color(0xFFD45B57) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FoodMacroText extends StatelessWidget {
  const _FoodMacroText({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label ${_decimal(value)} g',
      style: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}

class _FoodCatalogLoading extends StatelessWidget {
  const _FoodCatalogLoading();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerLow;
    return ListView.separated(
      key: const ValueKey('food-catalog-loading'),
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
      itemCount: 5,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) => Container(
        height: 122,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class _EmptyFoodCatalog extends StatelessWidget {
  const _EmptyFoodCatalog({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off,
              size: 44,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

String _normalizeFoodSearch(String value) {
  return value
      .trim()
      .toLowerCase()
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ı', 'i')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u')
      .replaceAll('\u0307', '');
}

class FoodAmountScreen extends ConsumerStatefulWidget {
  const FoodAmountScreen({
    super.key,
    required this.mealType,
    required this.date,
    required this.food,
  });

  final MealType mealType;
  final DateTime date;
  final FoodItem food;

  @override
  ConsumerState<FoodAmountScreen> createState() => _FoodAmountScreenState();
}

class _FoodAmountScreenState extends ConsumerState<FoodAmountScreen> {
  late final TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: _decimal(widget.food.servingQuantity),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(nutritionActionControllerProvider);
    final quantity = _quantity;
    final values = widget.food.valuesFor(quantity ?? 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Porsiyon belirle')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.food.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (widget.food.brand != null) ...[
                    const SizedBox(height: 4),
                    Text(widget.food.brand!),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${widget.mealType.name} · ${_fullDateLabel(widget.date)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _quantityController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Miktar',
                      suffixText: widget.food.servingUnit,
                      helperText:
                          'Referans porsiyon: ${_decimal(widget.food.servingQuantity)} ${widget.food.servingUnit}',
                    ),
                    onChanged: (value) => setState(() {}),
                  ),
                  const SizedBox(height: 24),
                  _AmountPreview(values: values),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: action.isLoading || quantity == null
                      ? null
                      : _save,
                  icon: action.isLoading
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_task),
                  label: const Text('Öğüne ekle'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double? get _quantity {
    final value = double.tryParse(
      _quantityController.text.trim().replaceAll(',', '.'),
    );
    return value != null && value > 0 ? value : null;
  }

  Future<void> _save() async {
    final quantity = _quantity;
    if (quantity == null) return;
    final added = await ref
        .read(nutritionActionControllerProvider.notifier)
        .addFoodEntry(
          AddFoodEntryInput(
            date: widget.date,
            mealTypeId: widget.mealType.id,
            food: widget.food,
            quantity: quantity,
          ),
        );
    if (added && mounted) {
      Navigator.of(context).pop(true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yiyecek öğüne eklenemedi.')),
      );
    }
  }
}

class EditFoodEntryScreen extends ConsumerStatefulWidget {
  const EditFoodEntryScreen({super.key, required this.entry});

  final FoodEntry entry;

  @override
  ConsumerState<EditFoodEntryScreen> createState() =>
      _EditFoodEntryScreenState();
}

class _EditFoodEntryScreenState extends ConsumerState<EditFoodEntryScreen> {
  late final TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: _decimal(widget.entry.quantity),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(nutritionActionControllerProvider);
    final quantity = _quantity;
    final values = widget.entry.valuesFor(quantity ?? 0);
    return Scaffold(
      appBar: AppBar(title: const Text('Kaydı düzenle')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    widget.entry.foodName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Bu kaydın mevcut snapshot değerleri yeni miktara göre ölçeklenir.',
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _quantityController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Miktar',
                      suffixText: widget.entry.unit,
                    ),
                    onChanged: (value) => setState(() {}),
                  ),
                  const SizedBox(height: 24),
                  _AmountPreview(values: values),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: action.isLoading || quantity == null
                      ? null
                      : _save,
                  icon: action.isLoading
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Değişiklikleri kaydet'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  double? get _quantity {
    final value = double.tryParse(
      _quantityController.text.trim().replaceAll(',', '.'),
    );
    return value != null && value > 0 ? value : null;
  }

  Future<void> _save() async {
    final quantity = _quantity;
    if (quantity == null) return;
    final updated = await ref
        .read(nutritionActionControllerProvider.notifier)
        .updateFoodEntry(
          UpdateFoodEntryInput(entry: widget.entry, quantity: quantity),
        );
    if (updated && mounted) {
      Navigator.of(context).pop(true);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Beslenme kaydı güncellenemedi.')),
      );
    }
  }
}

class CustomFoodScreen extends ConsumerStatefulWidget {
  const CustomFoodScreen({super.key});

  @override
  ConsumerState<CustomFoodScreen> createState() => _CustomFoodScreenState();
}

class _CustomFoodScreenState extends ConsumerState<CustomFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _servingController = TextEditingController(text: '100');
  final _calorieController = TextEditingController();
  final _proteinController = TextEditingController(text: '0');
  final _carbohydrateController = TextEditingController(text: '0');
  final _fatController = TextEditingController(text: '0');
  var _unit = 'g';

  @override
  void dispose() {
    _nameController.dispose();
    _servingController.dispose();
    _calorieController.dispose();
    _proteinController.dispose();
    _carbohydrateController.dispose();
    _fatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(nutritionActionControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Özel yiyecek oluştur')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Yiyecek adı',
                        prefixIcon: Icon(Icons.restaurant_outlined),
                      ),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                          ? 'Yiyecek adı gerekli.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      key: ValueKey(_unit),
                      initialValue: _unit,
                      decoration: const InputDecoration(
                        labelText: 'Birim',
                        prefixIcon: Icon(Icons.straighten),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'g', child: Text('Gram (g)')),
                        DropdownMenuItem(
                          value: 'ml',
                          child: Text('Mililitre (ml)'),
                        ),
                        DropdownMenuItem(value: 'adet', child: Text('Adet')),
                      ],
                      onChanged: action.isLoading
                          ? null
                          : (value) {
                              if (value == null) return;
                              setState(() {
                                _unit = value;
                                _servingController.text = value == 'adet'
                                    ? '1'
                                    : '100';
                              });
                            },
                    ),
                    const SizedBox(height: 14),
                    _NumberFormField(
                      controller: _servingController,
                      label: 'Temel miktar',
                      suffix: _unit,
                      positive: true,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Temel miktarın besin değerleri',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _NumberFormField(
                      controller: _calorieController,
                      label: 'Kalori',
                      suffix: 'kcal',
                    ),
                    const SizedBox(height: 12),
                    _NumberFormField(
                      controller: _proteinController,
                      label: 'Protein',
                      suffix: 'g',
                    ),
                    const SizedBox(height: 12),
                    _NumberFormField(
                      controller: _carbohydrateController,
                      label: 'Karbonhidrat',
                      suffix: 'g',
                    ),
                    const SizedBox(height: 12),
                    _NumberFormField(
                      controller: _fatController,
                      label: 'Yağ',
                      suffix: 'g',
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: action.isLoading ? null : _save,
                  icon: action.isLoading
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Yiyeceği oluştur'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final food = await ref
        .read(nutritionActionControllerProvider.notifier)
        .createCustomFood(
          CustomFoodInput(
            name: _nameController.text.trim(),
            servingQuantity: _parseNumber(_servingController.text),
            servingUnit: _unit,
            calories: _parseNumber(_calorieController.text),
            proteinG: _parseNumber(_proteinController.text),
            carbohydrateG: _parseNumber(_carbohydrateController.text),
            fatG: _parseNumber(_fatController.text),
          ),
        );
    if (food != null && mounted) {
      Navigator.of(context).pop(food);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Özel yiyecek oluşturulamadı.')),
      );
    }
  }
}

class _NumberFormField extends StatelessWidget {
  const _NumberFormField({
    required this.controller,
    required this.label,
    required this.suffix,
    this.positive = false,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))],
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      validator: (value) {
        final number = _tryParseNumber(value ?? '');
        if (number == null) return 'Geçerli bir değer gir.';
        if (positive && number <= 0) return 'Değer sıfırdan büyük olmalı.';
        if (!positive && number < 0) return 'Değer negatif olamaz.';
        return null;
      },
    );
  }
}

class _AmountPreview extends StatelessWidget {
  const _AmountPreview({required this.values});

  final NutritionValues values;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Porsiyon özeti',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _AmountMetric(
                  value: '${values.calories.round()}',
                  label: 'kcal',
                ),
              ),
              Expanded(
                child: _AmountMetric(
                  value: values.proteinG.toStringAsFixed(1),
                  label: 'protein',
                ),
              ),
              Expanded(
                child: _AmountMetric(
                  value: values.carbohydrateG.toStringAsFixed(1),
                  label: 'karb.',
                ),
              ),
              Expanded(
                child: _AmountMetric(
                  value: values.fatG.toStringAsFixed(1),
                  label: 'yağ',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountMetric extends StatelessWidget {
  const _AmountMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

double _progress(double value, double target) {
  if (target <= 0) return 0;
  return (value / target).clamp(0, 1).toDouble();
}

double _parseNumber(String value) {
  return _tryParseNumber(value) ?? 0;
}

double? _tryParseNumber(String value) {
  return double.tryParse(value.trim().replaceAll(',', '.'));
}

String _decimal(double value) {
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
}

String _relativeDateLabel(DateTime date) {
  final today = DateUtils.dateOnly(DateTime.now());
  final selected = DateUtils.dateOnly(date);
  final difference = selected.difference(today).inDays;
  return switch (difference) {
    -1 => 'Dün',
    0 => 'Bugün',
    1 => 'Yarın',
    _ => _weekdays[selected.weekday - 1],
  };
}

String _fullDateLabel(DateTime date) {
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}

const _months = [
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];

const _weekdays = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];
