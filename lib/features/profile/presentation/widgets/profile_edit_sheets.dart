import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:fittrack/features/profile/presentation/controllers/profile_controller.dart';
import 'package:fittrack/features/profile/presentation/widgets/profile_labels.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<bool?> showBasicProfileSheet(
  BuildContext context,
  ProfileSnapshot profile,
) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _BasicProfileSheet(profile: profile),
  );
}

Future<bool?> showWeightSheet(BuildContext context, ProfileSnapshot profile) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _WeightSheet(profile: profile),
  );
}

Future<bool?> showTargetsSheet(BuildContext context, ProfileSnapshot profile) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _TargetsSheet(profile: profile),
  );
}

class _BasicProfileSheet extends ConsumerStatefulWidget {
  const _BasicProfileSheet({required this.profile});

  final ProfileSnapshot profile;

  @override
  ConsumerState<_BasicProfileSheet> createState() => _BasicProfileSheetState();
}

class _BasicProfileSheetState extends ConsumerState<_BasicProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _heightController;
  late final TextEditingController _birthDateController;
  String? _gender;
  DateTime? _birthDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.profile.displayName);
    _heightController = TextEditingController(
      text: _editableDecimal(widget.profile.heightCm),
    );
    _birthDate = widget.profile.birthDate;
    _birthDateController = TextEditingController(
      text: _birthDate == null ? '' : _date(_birthDate!),
    );
    _gender = widget.profile.gender;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(profileControllerProvider);
    return _SheetFrame(
      title: 'Kişisel bilgileri düzenle',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              key: const Key('profile-name-field'),
              controller: _nameController,
              enabled: !action.isLoading,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Ad'),
              validator: (value) => (value?.trim().length ?? 0) < 2
                  ? 'En az 2 karakter girin.'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('profile-gender-field'),
              initialValue: _gender,
              decoration: const InputDecoration(labelText: 'Cinsiyet'),
              items: ProfileLabels.genders.entries
                  .map(
                    (entry) => DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                  )
                  .toList(),
              onChanged: action.isLoading
                  ? null
                  : (value) => setState(() => _gender = value),
              validator: (value) => value == null ? 'Cinsiyet seçin.' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('profile-birth-date-field'),
              controller: _birthDateController,
              readOnly: true,
              enabled: !action.isLoading,
              decoration: const InputDecoration(
                labelText: 'Doğum tarihi',
                suffixIcon: Icon(Icons.calendar_today_outlined),
              ),
              onTap: _selectBirthDate,
              validator: (_) {
                final age = _birthDate == null ? null : _age(_birthDate!);
                return age == null || age < 13 || age > 100
                    ? 'Yaş 13 ile 100 arasında olmalı.'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            _NumberField(
              key: const Key('profile-height-field'),
              controller: _heightController,
              label: 'Boy',
              suffix: 'cm',
              min: 50,
              max: 260,
              enabled: !action.isLoading,
            ),
            _MutationError(action: action),
            const SizedBox(height: 20),
            _SaveButton(
              buttonKey: const Key('save-basic-profile'),
              isLoading: action.isLoading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectBirthDate() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final lastDate = DateTime(now.year - 13, now.month, now.day);
    final firstDate = DateTime(now.year - 100, now.month, now.day);
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate?.clamp(firstDate, lastDate) ?? lastDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (selected != null && mounted) {
      setState(() {
        _birthDate = selected;
        _birthDateController.text = _date(selected);
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final saved = await ref
        .read(profileControllerProvider.notifier)
        .updateBasicProfile(
          BasicProfileUpdate(
            displayName: _nameController.text.trim(),
            gender: _gender!,
            birthDate: _birthDate!,
            heightCm: _parse(_heightController.text)!,
          ),
        );
    if (saved && mounted) Navigator.pop(context, true);
  }
}

class _WeightSheet extends ConsumerStatefulWidget {
  const _WeightSheet({required this.profile});

  final ProfileSnapshot profile;

  @override
  ConsumerState<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends ConsumerState<_WeightSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: _editableDecimal(widget.profile.currentWeightKg),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(profileControllerProvider);
    return _SheetFrame(
      title: 'Kilo güncelle',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _NumberField(
              key: const Key('profile-weight-field'),
              controller: _controller,
              label: 'Güncel kilo',
              suffix: 'kg',
              min: 20,
              max: 500,
              enabled: !action.isLoading,
              autofocus: true,
            ),
            _MutationError(action: action),
            const SizedBox(height: 20),
            _SaveButton(
              buttonKey: const Key('save-profile-weight'),
              isLoading: action.isLoading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final saved = await ref
        .read(profileControllerProvider.notifier)
        .addWeightMeasurement(
          WeightMeasurementInput(
            valueKg: _parse(_controller.text)!,
            measuredAt: DateTime.now(),
          ),
        );
    if (saved && mounted) Navigator.pop(context, true);
  }
}

class _TargetsSheet extends ConsumerStatefulWidget {
  const _TargetsSheet({required this.profile});

  final ProfileSnapshot profile;

  @override
  ConsumerState<_TargetsSheet> createState() => _TargetsSheetState();
}

class _TargetsSheetState extends ConsumerState<_TargetsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _targetWeight;
  late final TextEditingController _frequency;
  late final TextEditingController _calories;
  late final TextEditingController _protein;
  late final TextEditingController _carbohydrate;
  late final TextEditingController _fat;
  late final TextEditingController _water;
  String? _goal;
  String? _trainingLevel;
  String? _activityLevel;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _targetWeight = TextEditingController(
      text: _editableDecimal(profile.targetWeightKg),
    );
    _frequency = TextEditingController(
      text: profile.weeklyTrainingFrequency?.toString() ?? '',
    );
    _calories = TextEditingController(
      text: profile.dailyCalorieTarget?.toString() ?? '',
    );
    _protein = TextEditingController(
      text: _editableDecimal(profile.proteinTargetG),
    );
    _carbohydrate = TextEditingController(
      text: _editableDecimal(profile.carbohydrateTargetG),
    );
    _fat = TextEditingController(text: _editableDecimal(profile.fatTargetG));
    _water = TextEditingController(text: profile.waterTargetMl.toString());
    _goal = profile.mainGoal;
    _trainingLevel = profile.trainingLevel;
    _activityLevel = profile.dailyActivityLevel;
  }

  @override
  void dispose() {
    for (final controller in [
      _targetWeight,
      _frequency,
      _calories,
      _protein,
      _carbohydrate,
      _fat,
      _water,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = ref.watch(profileControllerProvider);
    return _SheetFrame(
      title: 'Hedefleri düzenle',
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            _SelectionField(
              fieldKey: const Key('profile-goal-field'),
              label: 'Ana hedef',
              value: _goal,
              values: ProfileLabels.goals,
              enabled: !action.isLoading,
              onChanged: (value) => setState(() => _goal = value),
            ),
            const SizedBox(height: 12),
            _SelectionField(
              fieldKey: const Key('profile-level-field'),
              label: 'Antrenman seviyesi',
              value: _trainingLevel,
              values: ProfileLabels.trainingLevels,
              enabled: !action.isLoading,
              onChanged: (value) => setState(() => _trainingLevel = value),
            ),
            const SizedBox(height: 12),
            _SelectionField(
              fieldKey: const Key('profile-activity-field'),
              label: 'Günlük aktivite',
              value: _activityLevel,
              values: ProfileLabels.activityLevels,
              enabled: !action.isLoading,
              onChanged: (value) => setState(() => _activityLevel = value),
            ),
            const SizedBox(height: 12),
            _NumberField(
              key: const Key('profile-target-weight-field'),
              controller: _targetWeight,
              label: 'Hedef kilo',
              suffix: 'kg',
              min: 20,
              max: 500,
              enabled: !action.isLoading,
            ),
            const SizedBox(height: 12),
            _NumberField(
              key: const Key('profile-frequency-field'),
              controller: _frequency,
              label: 'Haftalık antrenman',
              suffix: 'gün',
              min: 1,
              max: 7,
              decimal: false,
              enabled: !action.isLoading,
            ),
            const SizedBox(height: 12),
            _NumberField(
              key: const Key('profile-calorie-field'),
              controller: _calories,
              label: 'Günlük kalori',
              suffix: 'kcal',
              min: 500,
              max: 15000,
              decimal: false,
              enabled: !action.isLoading,
            ),
            const SizedBox(height: 12),
            _NumberField(
              key: const Key('profile-protein-field'),
              controller: _protein,
              label: 'Protein',
              suffix: 'g',
              min: 0,
              enabled: !action.isLoading,
            ),
            const SizedBox(height: 12),
            _NumberField(
              key: const Key('profile-carbohydrate-field'),
              controller: _carbohydrate,
              label: 'Karbonhidrat',
              suffix: 'g',
              min: 0,
              enabled: !action.isLoading,
            ),
            const SizedBox(height: 12),
            _NumberField(
              key: const Key('profile-fat-field'),
              controller: _fat,
              label: 'Yağ',
              suffix: 'g',
              min: 0,
              enabled: !action.isLoading,
            ),
            const SizedBox(height: 12),
            _NumberField(
              key: const Key('profile-water-field'),
              controller: _water,
              label: 'Su hedefi',
              suffix: 'ml',
              min: 250,
              max: 20000,
              decimal: false,
              enabled: !action.isLoading,
            ),
            _MutationError(action: action),
            const SizedBox(height: 20),
            _SaveButton(
              buttonKey: const Key('save-profile-targets'),
              isLoading: action.isLoading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final calories = _parse(_calories.text)!.round();
    final protein = _parse(_protein.text)!;
    final carbohydrate = _parse(_carbohydrate.text)!;
    final fat = _parse(_fat.text)!;
    final profile = widget.profile;
    final calorieChanged = calories != profile.dailyCalorieTarget;
    final macrosChanged =
        protein != profile.proteinTargetG ||
        carbohydrate != profile.carbohydrateTargetG ||
        fat != profile.fatTargetG;
    final saved = await ref
        .read(profileControllerProvider.notifier)
        .updateTargets(
          ProfileTargetsUpdate(
            targetWeightKg: _parse(_targetWeight.text)!,
            mainGoal: _goal!,
            trainingLevel: _trainingLevel!,
            weeklyTrainingFrequency: _parse(_frequency.text)!.round(),
            dailyActivityLevel: _activityLevel!,
            dailyCalorieTarget: calories,
            proteinTargetG: protein,
            carbohydrateTargetG: carbohydrate,
            fatTargetG: fat,
            waterTargetMl: _parse(_water.text)!.round(),
            calorieTargetIsManual:
                profile.calorieTargetIsManual || calorieChanged,
            macroTargetsAreManual:
                profile.macroTargetsAreManual || macrosChanged,
          ),
        );
    if (saved && mounted) Navigator.pop(context, true);
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

class _SelectionField extends StatelessWidget {
  const _SelectionField({
    required this.fieldKey,
    required this.label,
    required this.value,
    required this.values,
    required this.enabled,
    required this.onChanged,
  });

  final Key fieldKey;
  final String label;
  final String? value;
  final Map<String, String> values;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: fieldKey,
      initialValue: values.containsKey(value) ? value : null,
      decoration: InputDecoration(labelText: label),
      items: values.entries
          .map(
            (entry) =>
                DropdownMenuItem(value: entry.key, child: Text(entry.value)),
          )
          .toList(),
      onChanged: enabled ? onChanged : null,
      validator: (selected) => selected == null ? '$label seçin.' : null,
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    super.key,
    required this.controller,
    required this.label,
    required this.suffix,
    required this.min,
    this.max,
    required this.enabled,
    this.decimal = true,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final double min;
  final double? max;
  final bool enabled;
  final bool decimal;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          decimal ? RegExp(r'[0-9,.]') : RegExp(r'[0-9]'),
        ),
      ],
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      validator: (value) {
        final parsed = _parse(value ?? '');
        if (parsed == null || parsed < min || (max != null && parsed > max!)) {
          return max == null
              ? 'En az ${_displayDecimal(min)}'
              : '${_displayDecimal(min)} - ${_displayDecimal(max!)}';
        }
        return null;
      },
    );
  }
}

class _MutationError extends StatelessWidget {
  const _MutationError({required this.action});

  final AsyncValue<void> action;

  @override
  Widget build(BuildContext context) {
    if (!action.hasError) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        'Değişiklikler kaydedilemedi. Lütfen tekrar deneyin.',
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}

class _SaveButton extends StatelessWidget {
  const _SaveButton({
    required this.buttonKey,
    required this.isLoading,
    required this.onPressed,
  });

  final Key buttonKey;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      key: buttonKey,
      onPressed: isLoading ? null : onPressed,
      icon: isLoading
          ? const SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.save_outlined),
      label: const Text('Kaydet'),
    );
  }
}

double? _parse(String value) =>
    double.tryParse(value.trim().replaceAll(',', '.'));

String _editableDecimal(num? value) {
  if (value == null) return '';
  final number = value.toDouble();
  return number.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
}

String _displayDecimal(num value) => _editableDecimal(value);

String _date(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}.'
    '${value.month.toString().padLeft(2, '0')}.${value.year}';

int _age(DateTime birthDate) {
  final now = DateTime.now();
  var age = now.year - birthDate.year;
  if (now.month < birthDate.month ||
      (now.month == birthDate.month && now.day < birthDate.day)) {
    age--;
  }
  return age;
}

extension on DateTime {
  DateTime clamp(DateTime first, DateTime last) {
    if (isBefore(first)) return first;
    if (isAfter(last)) return last;
    return this;
  }
}
