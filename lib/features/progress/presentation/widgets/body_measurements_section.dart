import 'dart:math' as math;

import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/presentation/controllers/progress_controller.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BodyMeasurementsSection extends ConsumerStatefulWidget {
  const BodyMeasurementsSection({super.key});

  @override
  ConsumerState<BodyMeasurementsSection> createState() =>
      _BodyMeasurementsSectionState();
}

class _BodyMeasurementsSectionState
    extends ConsumerState<BodyMeasurementsSection> {
  var _selectedType = BodyMeasurementType.waist;

  @override
  Widget build(BuildContext context) {
    final range = ref.watch(progressRangeProvider);
    final query = (type: _selectedType, range: range);
    final series = ref.watch(bodyMeasurementsProvider(query));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Vücut ölçümleri',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton.icon(
              onPressed: () => _openAddMeasurement(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Ölçüm ekle'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<BodyMeasurementType>(
          key: const Key('body-measurement-filter'),
          initialValue: _selectedType,
          decoration: const InputDecoration(labelText: 'Ölçüm türü'),
          items: [
            for (final type in BodyMeasurementType.values)
              DropdownMenuItem(value: type, child: Text(type.label)),
          ],
          onChanged: (value) {
            if (value != null) setState(() => _selectedType = value);
          },
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          child: series.when(
            loading: () => const SizedBox(
              height: 210,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stackTrace) => SizedBox(
              height: 210,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Vücut ölçümleri yüklenemedi.'),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () =>
                        ref.invalidate(bodyMeasurementsProvider(query)),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Tekrar dene'),
                  ),
                ],
              ),
            ),
            data: (data) => _MeasurementContent(series: data),
          ),
        ),
      ],
    );
  }

  Future<void> _openAddMeasurement(BuildContext context) async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => AddBodyMeasurementSheet(initialType: _selectedType),
    );
    if (added == true && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vücut ölçümü kaydedildi.')));
    }
  }
}

class _MeasurementContent extends StatelessWidget {
  const _MeasurementContent({required this.series});

  final BodyMeasurementSeries series;

  @override
  Widget build(BuildContext context) {
    final measurements = series.measurements;
    if (measurements.isEmpty) {
      return const SizedBox(
        height: 210,
        child: Center(child: Text('Bu aralıkta ölçüm kaydı yok.')),
      );
    }
    final latest = series.latest!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 8,
          children: [
            _ValueLabel(
              label: 'Son ölçüm',
              value: '${latest.valueCm.toStringAsFixed(1)} cm',
            ),
            _ValueLabel(
              label: '${series.range.days} günlük değişim',
              value: _change(series.changeCm),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 170,
          child: measurements.length == 1
              ? Center(
                  child: Text(
                    'Değişimi görmek için ikinci bir ölçüm ekle.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                )
              : _BodyMeasurementChart(measurements: measurements),
        ),
        const SizedBox(height: 8),
        for (final measurement in measurements.reversed.take(3))
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text('${measurement.valueCm.toStringAsFixed(1)} cm'),
            trailing: Text(_shortDate(measurement.measuredAt)),
          ),
      ],
    );
  }

  static String _change(double? value) {
    if (value == null) return 'Yeterli veri yok';
    final sign = value > 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(1)} cm';
  }
}

class _ValueLabel extends StatelessWidget {
  const _ValueLabel({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _BodyMeasurementChart extends StatelessWidget {
  const _BodyMeasurementChart({required this.measurements});

  final List<BodyMeasurement> measurements;

  @override
  Widget build(BuildContext context) {
    final values = measurements.map((item) => item.valueCm);
    final lowest = values.reduce(math.min);
    final highest = values.reduce(math.max);
    final padding = math.max(1, (highest - lowest) * 0.2);
    final primary = Theme.of(context).colorScheme.secondary;
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (measurements.length - 1).toDouble(),
        minY: lowest - padding,
        maxY: highest + padding,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(drawVerticalLine: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: math.max(1, (measurements.length - 1) ~/ 3).toDouble(),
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
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var index = 0; index < measurements.length; index++)
                FlSpot(index.toDouble(), measurements[index].valueCm),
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
}

class AddBodyMeasurementSheet extends ConsumerStatefulWidget {
  const AddBodyMeasurementSheet({super.key, required this.initialType});

  final BodyMeasurementType initialType;

  @override
  ConsumerState<AddBodyMeasurementSheet> createState() =>
      _AddBodyMeasurementSheetState();
}

class _AddBodyMeasurementSheetState
    extends ConsumerState<AddBodyMeasurementSheet> {
  final _formKey = GlobalKey<FormState>();
  final _valueController = TextEditingController();
  late BodyMeasurementType _type = widget.initialType;
  var _date = DateUtils.dateOnly(DateTime.now());

  @override
  void dispose() {
    _valueController.dispose();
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
              'Vücut ölçümü ekle',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<BodyMeasurementType>(
              key: const Key('body-measurement-type'),
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Ölçüm türü'),
              items: [
                for (final type in BodyMeasurementType.values)
                  DropdownMenuItem(value: type, child: Text(type.label)),
              ],
              onChanged: action.isLoading
                  ? null
                  : (value) {
                      if (value != null) setState(() => _type = value);
                    },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('body-measurement-value'),
              controller: _valueController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Ölçüm',
                suffixText: 'cm',
              ),
              validator: validateBodyMeasurementValue,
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
                'Vücut ölçümü kaydedilemedi.',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('save-body-measurement'),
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
    final value = parseBodyMeasurementValue(_valueController.text)!;
    final measuredAt = DateTime(_date.year, _date.month, _date.day, 12);
    final saved = await ref
        .read(progressControllerProvider.notifier)
        .addBodyMeasurement(
          AddBodyMeasurementInput(
            type: _type,
            valueCm: value,
            measuredAt: measuredAt,
          ),
        );
    if (saved && mounted) Navigator.pop(context, true);
  }
}

double? parseBodyMeasurementValue(String? value) {
  return double.tryParse((value ?? '').trim().replaceAll(',', '.'));
}

String? validateBodyMeasurementValue(String? value) {
  final normalized = (value ?? '').trim().replaceAll(',', '.');
  final parsed = double.tryParse(normalized);
  if (parsed == null) return 'Geçerli bir ölçüm gir.';
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalized)) {
    return 'En fazla iki ondalık basamak gir.';
  }
  if (parsed <= 0 || parsed > 999999.99) {
    return 'Ölçüm 0 ile 999999,99 cm arasında olmalı.';
  }
  return null;
}

String _shortDate(DateTime date) {
  return '${date.day}.${date.month.toString().padLeft(2, '0')}';
}

String _longDate(DateTime date) {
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
