import 'package:fittrack/app/router/app_router.dart';
import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/presentation/controllers/rest_timer_controller.dart';
import 'package:fittrack/features/workouts/presentation/controllers/workout_controller.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  var _exerciseIndex = 0;
  var _allowPop = false;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(workoutSessionProvider(widget.sessionId));
    final action = ref.watch(workoutControllerProvider);
    final timer = ref.watch(restTimerControllerProvider);

    ref.listen(workoutControllerProvider, (previous, next) {
      if (next.hasError && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('İşlem tamamlanamadı. Tekrar dene.')),
        );
      }
    });

    return PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmSaveAndExit();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Kaydet ve çık',
            onPressed: action.isLoading ? null : _confirmSaveAndExit,
            icon: const Icon(Icons.close),
          ),
          title: session.maybeWhen(
            data: (data) => Text(data.dayName),
            orElse: () => const Text('Aktif antrenman'),
          ),
          actions: [
            PopupMenuButton<_WorkoutMenuAction>(
              tooltip: 'Antrenman seçenekleri',
              onSelected: (value) {
                if (value == _WorkoutMenuAction.cancel) {
                  _confirmCancelWorkout();
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: _WorkoutMenuAction.cancel,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline),
                      SizedBox(width: 12),
                      Text('Antrenmanı yarıda bırak'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: session.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => AppErrorView(
            message: 'Aktif antrenman yüklenemedi.',
            onRetry: () =>
                ref.invalidate(workoutSessionProvider(widget.sessionId)),
          ),
          data: (data) {
            if (data.exercises.isEmpty) {
              return const Center(child: Text('Bu antrenmanda egzersiz yok.'));
            }
            if (_exerciseIndex >= data.exercises.length) {
              _exerciseIndex = data.exercises.length - 1;
            }
            return _WorkoutBody(
              session: data,
              exerciseIndex: _exerciseIndex,
              isSaving: action.isLoading,
              timer: timer,
              onPrevious: _exerciseIndex == 0
                  ? null
                  : () => setState(() => _exerciseIndex--),
              onNext: _exerciseIndex == data.exercises.length - 1
                  ? null
                  : () => setState(() => _exerciseIndex++),
              onCompleteSet: _completeSet,
              onSkipTimer: () =>
                  ref.read(restTimerControllerProvider.notifier).skip(),
              onFinish: () => _confirmCompleteWorkout(data),
            );
          },
        ),
      ),
    );
  }

  Future<bool> _completeSet(
    WorkoutExercise exercise,
    WorkoutSetEntry set,
    WorkoutSetInput input,
  ) async {
    final completed = await ref
        .read(workoutControllerProvider.notifier)
        .completeSet(widget.sessionId, set.id, input);
    if (!completed || !mounted) return false;

    final hasAnotherSet = exercise.sets.any(
      (candidate) => !candidate.isCompleted && candidate.id != set.id,
    );
    final session = ref.read(workoutSessionProvider(widget.sessionId)).value;
    final hasAnotherExercise =
        session != null && _exerciseIndex < session.exercises.length - 1;
    if (exercise.restSeconds > 0 && (hasAnotherSet || hasAnotherExercise)) {
      ref
          .read(restTimerControllerProvider.notifier)
          .start(exercise.restSeconds);
    }
    if (!hasAnotherSet && hasAnotherExercise) {
      setState(() => _exerciseIndex++);
    }
    return true;
  }

  Future<void> _confirmSaveAndExit() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Antrenmandan çıkılsın mı?'),
        content: const Text(
          'İlerlemen kaydedildi. Daha sonra kaldığın yerden devam edebilirsin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Devam et'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.save_outlined),
            label: const Text('Kaydet ve çık'),
          ),
        ],
      ),
    );
    if (shouldExit == true && mounted) {
      _exitWorkout();
    }
  }

  Future<void> _confirmCancelWorkout() async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Antrenman yarıda bırakılsın mı?'),
        content: const Text(
          'Tamamlanan setler saklanır ancak bu antrenmana devam edemezsin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Yarıda bırak'),
          ),
        ],
      ),
    );
    if (shouldCancel != true || !mounted) return;
    final cancelled = await ref
        .read(workoutControllerProvider.notifier)
        .cancelWorkout(widget.sessionId);
    if (cancelled && mounted) {
      _exitWorkout();
    }
  }

  void _exitWorkout() {
    ref.read(restTimerControllerProvider.notifier).skip();
    setState(() => _allowPop = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(AppRoutes.home);
    });
  }

  Future<void> _confirmCompleteWorkout(WorkoutSessionModel session) async {
    final remaining = session.totalSetCount - session.completedSetCount;
    final shouldComplete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Antrenman tamamlansın mı?'),
        content: Text(
          remaining == 0
              ? 'Tüm setler tamamlandı. Harika iş.'
              : '$remaining set henüz tamamlanmadı. Yine de bitirmek istiyor musun?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Antrenmana dön'),
          ),
          FilledButton.icon(
            onPressed: session.completedSetCount == 0
                ? null
                : () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.flag_outlined),
            label: const Text('Antrenmanı bitir'),
          ),
        ],
      ),
    );
    if (shouldComplete != true || !mounted) return;

    final summary = await ref
        .read(workoutControllerProvider.notifier)
        .completeWorkout(widget.sessionId);
    if (summary != null && mounted) {
      ref.read(restTimerControllerProvider.notifier).skip();
      setState(() => _allowPop = true);
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (context) => WorkoutSummaryScreen(summary: summary),
        ),
      );
    }
  }
}

enum _WorkoutMenuAction { cancel }

class _WorkoutBody extends StatelessWidget {
  const _WorkoutBody({
    required this.session,
    required this.exerciseIndex,
    required this.isSaving,
    required this.timer,
    required this.onPrevious,
    required this.onNext,
    required this.onCompleteSet,
    required this.onSkipTimer,
    required this.onFinish,
  });

  final WorkoutSessionModel session;
  final int exerciseIndex;
  final bool isSaving;
  final RestTimerState timer;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final Future<bool> Function(
    WorkoutExercise exercise,
    WorkoutSetEntry set,
    WorkoutSetInput input,
  )
  onCompleteSet;
  final VoidCallback onSkipTimer;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final exercise = session.exercises[exerciseIndex];
    final progress = session.totalSetCount == 0
        ? 0.0
        : session.completedSetCount / session.totalSetCount;
    return Column(
      children: [
        LinearProgressIndicator(value: progress, minHeight: 5),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${session.completedSetCount}/${session.totalSetCount} set',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              Text(
                '${exerciseIndex + 1}/${session.exercises.length} egzersiz',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 140),
            children: [
              Row(
                children: [
                  IconButton.outlined(
                    tooltip: 'Önceki egzersiz',
                    onPressed: onPrevious,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          exercise.name,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _exerciseTypeLabel(exercise.exerciseType),
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.outlined(
                    tooltip: 'Sonraki egzersiz',
                    onPressed: onNext,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ...exercise.sets.map(
                (set) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SetEditor(
                    key: ValueKey(set.id),
                    exercise: exercise,
                    set: set,
                    enabled: !isSaving,
                    onComplete: (input) => onCompleteSet(exercise, set, input),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: isSaving || session.completedSetCount == 0
                    ? null
                    : onFinish,
                icon: const Icon(Icons.flag_outlined),
                label: const Text('Antrenmanı bitir'),
              ),
            ],
          ),
        ),
        if (timer.isRunning) _RestTimerBar(timer: timer, onSkip: onSkipTimer),
      ],
    );
  }
}

class _SetEditor extends StatefulWidget {
  const _SetEditor({
    super.key,
    required this.exercise,
    required this.set,
    required this.enabled,
    required this.onComplete,
  });

  final WorkoutExercise exercise;
  final WorkoutSetEntry set;
  final bool enabled;
  final Future<bool> Function(WorkoutSetInput input) onComplete;

  @override
  State<_SetEditor> createState() => _SetEditorState();
}

class _SetEditorState extends State<_SetEditor> {
  late final TextEditingController _weight;
  late final TextEditingController _reps;
  late final TextEditingController _duration;
  late final TextEditingController _distance;

  @override
  void initState() {
    super.initState();
    _weight = TextEditingController(text: _decimalText(widget.set.weightKg));
    _reps = TextEditingController(text: widget.set.reps?.toString() ?? '');
    _duration = TextEditingController(
      text: _durationText(
        widget.exercise.exerciseType,
        widget.set.durationSeconds,
      ),
    );
    _distance = TextEditingController(
      text: _decimalText(widget.set.distanceKm),
    );
  }

  @override
  void dispose() {
    _weight.dispose();
    _reps.dispose();
    _duration.dispose();
    _distance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final completed = widget.set.isCompleted;
    final type = widget.exercise.exerciseType;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: completed
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: completed
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${widget.set.setNumber}. set',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (completed)
                const Row(
                  children: [
                    Icon(Icons.check_circle, size: 18),
                    SizedBox(width: 5),
                    Text('Tamamlandı'),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (type == 'strength') ...[
                Expanded(
                  child: _NumberField(
                    controller: _weight,
                    label: 'Ağırlık',
                    suffix: 'kg',
                    decimal: true,
                    enabled: widget.enabled && !completed,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _NumberField(
                    controller: _reps,
                    label: 'Tekrar',
                    suffix: 'tekrar',
                    enabled: widget.enabled && !completed,
                  ),
                ),
              ] else ...[
                Expanded(
                  child: _NumberField(
                    controller: _duration,
                    label: 'Süre',
                    suffix: type == 'cardio' ? 'dk' : 'sn',
                    decimal: type == 'cardio',
                    enabled: widget.enabled && !completed,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: type == 'cardio'
                      ? _NumberField(
                          controller: _distance,
                          label: 'Mesafe',
                          suffix: 'km',
                          decimal: true,
                          enabled: widget.enabled && !completed,
                        )
                      : _NumberField(
                          controller: _reps,
                          label: 'Tekrar',
                          suffix: 'tekrar',
                          enabled: widget.enabled && !completed,
                        ),
                ),
              ],
            ],
          ),
          if (!completed) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: widget.enabled ? _submit : null,
                icon: const Icon(Icons.check),
                label: const Text('Seti tamamla'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final type = widget.exercise.exerciseType;
    final reps = int.tryParse(_reps.text.trim());
    final weight = double.tryParse(_weight.text.trim().replaceAll(',', '.'));
    final durationValue = double.tryParse(
      _duration.text.trim().replaceAll(',', '.'),
    );
    final distance = double.tryParse(
      _distance.text.trim().replaceAll(',', '.'),
    );
    final durationSeconds = durationValue == null
        ? null
        : type == 'cardio'
        ? (durationValue * 60).round()
        : durationValue.round();

    final valid = switch (type) {
      'strength' => reps != null && reps > 0 && (weight == null || weight >= 0),
      'cardio' =>
        (durationSeconds != null && durationSeconds > 0) ||
            (distance != null && distance > 0),
      _ =>
        (durationSeconds != null && durationSeconds > 0) ||
            (reps != null && reps > 0),
    };
    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Set için geçerli bir değer gir.')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    await widget.onComplete(
      WorkoutSetInput(
        weightKg: type == 'strength' ? weight : null,
        reps: type == 'cardio' ? null : reps,
        durationSeconds: type == 'strength' ? null : durationSeconds,
        distanceKm: type == 'cardio' ? distance : null,
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.suffix,
    required this.enabled,
    this.decimal = false,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final bool enabled;
  final bool decimal;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          decimal ? RegExp(r'[0-9,.]') : RegExp(r'[0-9]'),
        ),
      ],
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

class _RestTimerBar extends StatelessWidget {
  const _RestTimerBar({required this.timer, required this.onSkip});

  final RestTimerState timer;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final minutes = timer.remainingSeconds ~/ 60;
    final seconds = timer.remainingSeconds % 60;
    return Material(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          child: Row(
            children: [
              const Icon(Icons.timer_outlined),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dinlenme ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 5),
                    LinearProgressIndicator(value: timer.progress),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Timerı geç',
                onPressed: onSkip,
                icon: const Icon(Icons.skip_next),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WorkoutSummaryScreen extends StatelessWidget {
  const WorkoutSummaryScreen({super.key, required this.summary});

  final WorkoutSummary summary;

  @override
  Widget build(BuildContext context) {
    final minutes = (summary.durationSeconds / 60).ceil();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              Icon(
                Icons.emoji_events_outlined,
                size: 72,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 20),
              Text(
                'Antrenman tamamlandı',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Bugünün emeği kaydedildi.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(value: '$minutes', label: 'dakika'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryMetric(
                      value: '${summary.totalSets}',
                      label: 'set',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryMetric(
                      value: summary.totalVolumeKg.toStringAsFixed(0),
                      label: 'kg hacim',
                    ),
                  ),
                ],
              ),
              if (summary.newPrCount > 0) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.workspace_premium_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${summary.newPrCount} yeni kişisel rekor',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => context.go(AppRoutes.home),
                  icon: const Icon(Icons.check),
                  label: const Text('Tamam'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

String _exerciseTypeLabel(String value) => switch (value) {
  'strength' => 'Kuvvet',
  'cardio' => 'Kardiyo',
  'mobility' => 'Mobilite',
  _ => value,
};

String _decimalText(double? value) {
  if (value == null) return '';
  return value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();
}

String _durationText(String exerciseType, int? seconds) {
  if (seconds == null) return '';
  return exerciseType == 'cardio'
      ? _decimalText(seconds / 60)
      : seconds.toString();
}
