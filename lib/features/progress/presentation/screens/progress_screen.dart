import 'dart:math' as math;

import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/presentation/controllers/progress_controller.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRange = ref.watch(progressRangeProvider);
    final summary = ref.watch(progressSummaryProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(progressSummaryProvider);
        await ref.read(progressSummaryProvider.future);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'İlerleme',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Kilo ekle',
                    onPressed: () => _openAddWeight(context),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: SegmentedButton<ProgressRange>(
                segments: const [
                  ButtonSegment(
                    value: ProgressRange.sevenDays,
                    label: Text('7 gün'),
                  ),
                  ButtonSegment(
                    value: ProgressRange.thirtyDays,
                    label: Text('30 gün'),
                  ),
                ],
                selected: {selectedRange},
                onSelectionChanged: (selection) => ref
                    .read(progressRangeProvider.notifier)
                    .select(selection.first),
              ),
            ),
          ),
          summary.when(
            loading: () => const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => SliverFillRemaining(
              hasScrollBody: false,
              child: AppErrorView(
                message: 'İlerleme verileri yüklenemedi.',
                onRetry: () => ref.invalidate(progressSummaryProvider),
              ),
            ),
            data: (data) => SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              sliver: SliverList.list(
                children: [
                  if (data.isEmpty) const _EmptyProgressNotice(),
                  if (data.isEmpty) const SizedBox(height: 16),
                  _OverviewGrid(summary: data),
                  const SizedBox(height: 22),
                  _WeightSection(
                    summary: data,
                    onAddWeight: () => _openAddWeight(context),
                  ),
                  const SizedBox(height: 22),
                  _NutritionSection(summary: data),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddWeight(BuildContext context) async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _AddWeightSheet(),
    );
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kilo ölçümü kaydedildi.')));
    }
  }
}

class _EmptyProgressNotice extends StatelessWidget {
  const _EmptyProgressNotice();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: const Row(
        children: [
          Icon(Icons.insights_outlined),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'İlerleme verin henüz oluşmadı. İlk kilo ölçümünü ekleyebilirsin.',
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewGrid extends StatelessWidget {
  const _OverviewGrid({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _Metric(
        icon: Icons.monitor_weight_outlined,
        label: 'Güncel kilo',
        value: _kg(summary.currentWeightKg),
      ),
      _Metric(
        icon: Icons.flag_outlined,
        label: 'Hedef kilo',
        value: _kg(summary.targetWeightKg),
      ),
      _Metric(
        icon: Icons.route_outlined,
        label: 'Hedefe kalan',
        value: _kg(summary.remainingWeightKg),
      ),
      _Metric(
        icon: Icons.calendar_view_week_outlined,
        label: 'Bu hafta',
        value: '${summary.completedWorkoutsThisWeek} antrenman',
      ),
      _Metric(
        icon: Icons.fitness_center,
        label: 'Toplam',
        value: '${summary.totalCompletedWorkouts} antrenman',
      ),
      _Metric(
        icon: Icons.emoji_events_outlined,
        label: 'Kişisel rekor',
        value: '${summary.personalRecordCount}',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Genel özet',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.65,
          ),
          itemBuilder: (context, index) => _MetricTile(metric: metrics[index]),
        ),
      ],
    );
  }

  static String _kg(double? value) {
    return value == null ? 'Kayıt yok' : '${value.toStringAsFixed(1)} kg';
  }
}

class _Metric {
  const _Metric({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric});

  final _Metric metric;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(metric.icon, size: 20, color: colors.primary),
          Text(
            metric.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            metric.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _WeightSection extends StatelessWidget {
  const _WeightSection({required this.summary, required this.onAddWeight});

  final ProgressSummary summary;
  final VoidCallback onAddWeight;

  @override
  Widget build(BuildContext context) {
    final history = summary.weightHistory;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Kilo geçmişi',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton.icon(
              onPressed: onAddWeight,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Kilo ekle'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (summary.weightChangeKg != null) ...[
                Text(
                  'İlk kayıttan beri ${_signedKg(summary.weightChangeKg!)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
              ],
              if (history.isEmpty)
                const SizedBox(
                  height: 190,
                  child: Center(child: Text('Bu aralıkta kilo kaydı yok.')),
                )
              else
                SizedBox(
                  height: 190,
                  child: _WeightChart(measurements: history),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static String _signedKg(double value) {
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(1)} kg';
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.measurements});

  final List<WeightMeasurement> measurements;

  @override
  Widget build(BuildContext context) {
    final values = measurements.map((item) => item.valueKg);
    final lowest = values.reduce(math.min);
    final highest = values.reduce(math.max);
    final minY = (lowest - 2).floorToDouble();
    final maxY = (highest + 2).ceilToDouble();
    final lastIndex = math.max(1, measurements.length - 1).toDouble();
    final labelInterval = math
        .max(1, (measurements.length - 1) ~/ 3)
        .toDouble();
    final primary = Theme.of(context).colorScheme.primary;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: lastIndex,
        minY: minY,
        maxY: maxY,
        borderData: FlBorderData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: math.max(1, (maxY - minY) / 4),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              interval: math.max(1, (maxY - minY) / 4),
              getTitlesWidget: (value, meta) => Text(
                value.toStringAsFixed(0),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: labelInterval,
              getTitlesWidget: (value, meta) {
                final index = value.round();
                if (index < 0 || index >= measurements.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _shortDate(measurements[index].measuredAt),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(enabled: measurements.length > 1),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var index = 0; index < measurements.length; index++)
                FlSpot(index.toDouble(), measurements[index].valueKg),
            ],
            isCurved: measurements.length > 2,
            color: primary,
            barWidth: 3,
            dotData: FlDotData(show: measurements.length <= 10),
            belowBarData: BarAreaData(
              show: true,
              color: primary.withValues(alpha: 0.10),
            ),
          ),
        ],
      ),
    );
  }

  static String _shortDate(DateTime date) {
    return '${date.day}.${date.month.toString().padLeft(2, '0')}';
  }
}

class _NutritionSection extends StatelessWidget {
  const _NutritionSection({required this.summary});

  final ProgressSummary summary;

  @override
  Widget build(BuildContext context) {
    final target = summary.dailyCalorieTarget;
    final average = summary.averageCalories;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Kalori özeti',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Expanded(
                child: _NutritionMetric(
                  label: 'Günlük hedef',
                  value: target == null ? 'Hedef yok' : '$target kcal',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _NutritionMetric(
                  label: summary.nutritionLoggedDayCount == 0
                      ? 'Kayıtlı gün ort.'
                      : '${summary.nutritionLoggedDayCount} gün ort.',
                  value: average == null
                      ? 'Kayıt yok'
                      : '${average.round()} kcal',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NutritionMetric extends StatelessWidget {
  const _NutritionMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _AddWeightSheet extends ConsumerStatefulWidget {
  const _AddWeightSheet();

  @override
  ConsumerState<_AddWeightSheet> createState() => _AddWeightSheetState();
}

class _AddWeightSheetState extends ConsumerState<_AddWeightSheet> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  var _date = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(progressControllerProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Kilo ölçümü ekle',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Kilo',
                suffixText: 'kg',
              ),
              validator: (value) {
                final parsed = _parseWeight(value);
                if (parsed == null) return 'Geçerli bir kilo gir.';
                if (parsed < 20 || parsed > 500) {
                  return 'Kilo 20 ile 500 kg arasında olmalı.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text('Ölçüm tarihi'),
              subtitle: Text(_longDate(_date)),
              trailing: const Icon(Icons.chevron_right),
              onTap: action.isLoading ? null : _selectDate,
            ),
            if (action.hasError) ...[
              const SizedBox(height: 8),
              Text(
                'Kilo ölçümü kaydedilemedi.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: action.isLoading ? null : _save,
                icon: action.isLoading
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: const Text('Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateUtils.dateOnly(DateTime.now()),
    );
    if (selected != null && mounted) setState(() => _date = selected);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final value = _parseWeight(_controller.text)!;
    final measuredAt = DateTime(_date.year, _date.month, _date.day, 12);
    final saved = await ref
        .read(progressControllerProvider.notifier)
        .addWeight(AddWeightInput(valueKg: value, measuredAt: measuredAt));
    if (saved && mounted) Navigator.pop(context, true);
  }

  static double? _parseWeight(String? value) {
    return double.tryParse((value ?? '').trim().replaceAll(',', '.'));
  }

  static String _longDate(DateTime date) {
    const months = [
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
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
