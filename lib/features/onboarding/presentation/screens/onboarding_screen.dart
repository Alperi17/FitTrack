import 'package:fittrack/features/onboarding/domain/models/onboarding_input.dart';
import 'package:fittrack/features/onboarding/domain/services/nutrition_target_calculator.dart';
import 'package:fittrack/features/onboarding/presentation/controllers/onboarding_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  final _formKeys = List.generate(3, (_) => GlobalKey<FormState>());
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetWeightController = TextEditingController();

  int _step = 0;
  Gender _gender = Gender.male;
  MainGoal _goal = MainGoal.generalFitness;
  TrainingLevel _trainingLevel = TrainingLevel.beginner;
  ActivityLevel _activityLevel = ActivityLevel.moderatelyActive;
  int _weeklyFrequency = 3;
  final Set<String> _equipment = {'bodyweight'};

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _targetWeightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final submitState = ref.watch(onboardingControllerProvider);
    final isSaving = submitState.isLoading;

    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profilini oluşturalım'),
          automaticallyImplyLeading: false,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        _stepTitle,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      Text('${_step + 1} / 3'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(value: (_step + 1) / 3),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _PersonalStep(
                    formKey: _formKeys[0],
                    nameController: _nameController,
                    ageController: _ageController,
                    heightController: _heightController,
                    weightController: _weightController,
                    targetWeightController: _targetWeightController,
                    gender: _gender,
                    onGenderChanged: (value) => setState(() => _gender = value),
                  ),
                  _GoalsStep(
                    formKey: _formKeys[1],
                    goal: _goal,
                    trainingLevel: _trainingLevel,
                    activityLevel: _activityLevel,
                    weeklyFrequency: _weeklyFrequency,
                    onGoalChanged: (value) => setState(() => _goal = value),
                    onTrainingLevelChanged: (value) =>
                        setState(() => _trainingLevel = value),
                    onActivityLevelChanged: (value) =>
                        setState(() => _activityLevel = value),
                    onWeeklyFrequencyChanged: (value) =>
                        setState(() => _weeklyFrequency = value),
                  ),
                  _EquipmentStep(
                    formKey: _formKeys[2],
                    equipment: _equipment,
                    input: _tryBuildInput(),
                    onEquipmentChanged: (value, selected) {
                      setState(() {
                        selected
                            ? _equipment.add(value)
                            : _equipment.remove(value);
                      });
                    },
                  ),
                ],
              ),
            ),
            if (submitState.hasError)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Bilgiler kaydedilemedi. Tekrar deneyin.'),
                    ),
                  ],
                ),
              ),
            _BottomActions(
              step: _step,
              isSaving: isSaving,
              onBack: _previous,
              onNext: _next,
            ),
          ],
        ),
      ),
    );
  }

  String get _stepTitle => switch (_step) {
    0 => 'Temel bilgiler',
    1 => 'Hedef ve rutin',
    _ => 'Ekipman ve plan',
  };

  void _previous() {
    if (_step == 0) return;
    setState(() => _step--);
    _pageController.animateToPage(
      _step,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _next() async {
    FocusScope.of(context).unfocus();
    if (!(_formKeys[_step].currentState?.validate() ?? false)) return;
    if (_step < 2) {
      setState(() => _step++);
      await _pageController.animateToPage(
        _step,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    final input = _tryBuildInput();
    if (input == null || _equipment.isEmpty) return;
    await ref.read(onboardingControllerProvider.notifier).complete(input);
  }

  OnboardingInput? _tryBuildInput() {
    final age = int.tryParse(_ageController.text);
    final height = double.tryParse(_heightController.text.replaceAll(',', '.'));
    final weight = double.tryParse(_weightController.text.replaceAll(',', '.'));
    final targetWeight = double.tryParse(
      _targetWeightController.text.replaceAll(',', '.'),
    );
    if (age == null ||
        height == null ||
        weight == null ||
        targetWeight == null) {
      return null;
    }
    return OnboardingInput(
      displayName: _nameController.text.trim(),
      gender: _gender,
      age: age,
      heightCm: height,
      currentWeightKg: weight,
      targetWeightKg: targetWeight,
      mainGoal: _goal,
      trainingLevel: _trainingLevel,
      weeklyTrainingFrequency: _weeklyFrequency,
      equipmentAccess: Set.of(_equipment),
      activityLevel: _activityLevel,
    );
  }
}

class _PersonalStep extends StatelessWidget {
  const _PersonalStep({
    required this.formKey,
    required this.nameController,
    required this.ageController,
    required this.heightController,
    required this.weightController,
    required this.targetWeightController,
    required this.gender,
    required this.onGenderChanged,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController ageController;
  final TextEditingController heightController;
  final TextEditingController weightController;
  final TextEditingController targetWeightController;
  final Gender gender;
  final ValueChanged<Gender> onGenderChanged;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(
            'Sana uygun hedefleri hesaplamak için birkaç bilgiye ihtiyacımız var.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Adın',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (value) => (value?.trim().length ?? 0) < 2
                ? 'En az 2 karakter girin.'
                : null,
          ),
          const SizedBox(height: 20),
          const _SectionLabel('Cinsiyet'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: Gender.values.map((value) {
              return ChoiceChip(
                label: Text(_genderLabel(value)),
                selected: gender == value,
                onSelected: (_) => onGenderChanged(value),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _NumberField(
                  controller: ageController,
                  label: 'Yaş',
                  suffix: 'yıl',
                  min: 13,
                  max: 100,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NumberField(
                  controller: heightController,
                  label: 'Boy',
                  suffix: 'cm',
                  min: 50,
                  max: 260,
                  allowDecimal: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _NumberField(
                  controller: weightController,
                  label: 'Kilo',
                  suffix: 'kg',
                  min: 20,
                  max: 500,
                  allowDecimal: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _NumberField(
                  controller: targetWeightController,
                  label: 'Hedef kilo',
                  suffix: 'kg',
                  min: 20,
                  max: 500,
                  allowDecimal: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalsStep extends StatelessWidget {
  const _GoalsStep({
    required this.formKey,
    required this.goal,
    required this.trainingLevel,
    required this.activityLevel,
    required this.weeklyFrequency,
    required this.onGoalChanged,
    required this.onTrainingLevelChanged,
    required this.onActivityLevelChanged,
    required this.onWeeklyFrequencyChanged,
  });

  final GlobalKey<FormState> formKey;
  final MainGoal goal;
  final TrainingLevel trainingLevel;
  final ActivityLevel activityLevel;
  final int weeklyFrequency;
  final ValueChanged<MainGoal> onGoalChanged;
  final ValueChanged<TrainingLevel> onTrainingLevelChanged;
  final ValueChanged<ActivityLevel> onActivityLevelChanged;
  final ValueChanged<int> onWeeklyFrequencyChanged;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const _SectionLabel('Ana hedefin'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: MainGoal.values.map((value) {
              return ChoiceChip(
                label: Text(_goalLabel(value)),
                selected: goal == value,
                onSelected: (_) => onGoalChanged(value),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const _SectionLabel('Antrenman seviyen'),
          SegmentedButton<TrainingLevel>(
            segments: TrainingLevel.values
                .map(
                  (value) => ButtonSegment(
                    value: value,
                    label: Text(_levelLabel(value)),
                  ),
                )
                .toList(),
            selected: {trainingLevel},
            onSelectionChanged: (value) => onTrainingLevelChanged(value.first),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: _SectionLabel('Haftalık antrenman')),
              Text(
                '$weeklyFrequency gün',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          Slider(
            value: weeklyFrequency.toDouble(),
            min: 1,
            max: 7,
            divisions: 6,
            label: '$weeklyFrequency gün',
            onChanged: (value) => onWeeklyFrequencyChanged(value.round()),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ActivityLevel>(
            initialValue: activityLevel,
            decoration: const InputDecoration(
              labelText: 'Günlük aktivite seviyen',
              prefixIcon: Icon(Icons.directions_walk),
            ),
            items: ActivityLevel.values
                .map(
                  (value) => DropdownMenuItem(
                    value: value,
                    child: Text(_activityLabel(value)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) onActivityLevelChanged(value);
            },
          ),
        ],
      ),
    );
  }
}

class _EquipmentStep extends StatelessWidget {
  const _EquipmentStep({
    required this.formKey,
    required this.equipment,
    required this.input,
    required this.onEquipmentChanged,
  });

  final GlobalKey<FormState> formKey;
  final Set<String> equipment;
  final OnboardingInput? input;
  final void Function(String value, bool selected) onEquipmentChanged;

  static const equipmentOptions = {
    'bodyweight': 'Vücut ağırlığı',
    'dumbbells': 'Dambıl',
    'barbell': 'Barbell',
    'machines': 'Makineler',
    'resistance_bands': 'Direnç bandı',
  };

  @override
  Widget build(BuildContext context) {
    final targets = input == null
        ? null
        : NutritionTargetCalculator.calculate(input!);
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const _SectionLabel('Kullanabildiğin ekipmanlar'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: equipmentOptions.entries.map((entry) {
              return FilterChip(
                label: Text(entry.value),
                selected: equipment.contains(entry.key),
                onSelected: (selected) =>
                    onEquipmentChanged(entry.key, selected),
              );
            }).toList(),
          ),
          if (equipment.isEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'En az bir seçenek belirleyin.',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 28),
          Text(
            'Başlangıç planın',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (targets != null)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: Column(
                children: [
                  _SummaryRow(
                    icon: Icons.local_fire_department_outlined,
                    label: 'Günlük enerji',
                    value: '${targets.dailyCalories} kcal',
                  ),
                  _SummaryRow(
                    icon: Icons.restaurant_outlined,
                    label: 'Makrolar',
                    value:
                        '${targets.proteinGrams.round()}P  '
                        '${targets.carbohydrateGrams.round()}K  '
                        '${targets.fatGrams.round()}Y',
                  ),
                  _SummaryRow(
                    icon: Icons.water_drop_outlined,
                    label: 'Su hedefi',
                    value:
                        '${(targets.waterTargetMl / 1000).toStringAsFixed(1)} L',
                    showDivider: false,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.step,
    required this.isSaving,
    required this.onBack,
    required this.onNext,
  });

  final int step;
  final bool isSaving;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (step > 0)
              IconButton.filledTonal(
                tooltip: 'Geri',
                onPressed: isSaving ? null : onBack,
                icon: const Icon(Icons.arrow_back),
              ),
            if (step > 0) const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: isSaving ? null : onNext,
                icon: isSaving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(step == 2 ? Icons.check : Icons.arrow_forward),
                label: Text(step == 2 ? 'Planımı oluştur' : 'Devam et'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.suffix,
    required this.min,
    required this.max,
    this.allowDecimal = false,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final double min;
  final double max;
  final bool allowDecimal;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          allowDecimal ? RegExp(r'[0-9,.]') : RegExp(r'[0-9]'),
        ),
      ],
      decoration: InputDecoration(labelText: label, suffixText: suffix),
      validator: (value) {
        final parsed = double.tryParse((value ?? '').replaceAll(',', '.'));
        if (parsed == null || parsed < min || parsed > max) {
          return '$min - $max';
        }
        return null;
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
        if (showDivider) const Divider(height: 24),
      ],
    );
  }
}

String _genderLabel(Gender value) => switch (value) {
  Gender.male => 'Erkek',
  Gender.female => 'Kadın',
  Gender.preferNotToSay => 'Belirtmek istemiyorum',
};

String _goalLabel(MainGoal value) => switch (value) {
  MainGoal.weightLoss => 'Kilo vermek',
  MainGoal.weightMaintenance => 'Kiloyu korumak',
  MainGoal.muscleGain => 'Kas kazanmak',
  MainGoal.strengthGain => 'Güçlenmek',
  MainGoal.generalFitness => 'Genel fitness',
};

String _levelLabel(TrainingLevel value) => switch (value) {
  TrainingLevel.beginner => 'Başlangıç',
  TrainingLevel.intermediate => 'Orta',
  TrainingLevel.advanced => 'İleri',
};

String _activityLabel(ActivityLevel value) => switch (value) {
  ActivityLevel.sedentary => 'Hareketsiz',
  ActivityLevel.lightlyActive => 'Hafif hareketli',
  ActivityLevel.moderatelyActive => 'Orta hareketli',
  ActivityLevel.veryActive => 'Çok hareketli',
  ActivityLevel.extraActive => 'Ekstra hareketli',
};
