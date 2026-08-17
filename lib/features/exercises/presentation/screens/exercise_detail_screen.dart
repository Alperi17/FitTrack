import 'package:fittrack/core/widgets/app_error_view.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_detail.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_media.dart';
import 'package:fittrack/features/exercises/presentation/providers/exercise_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ExerciseDetailScreen extends ConsumerWidget {
  const ExerciseDetailScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(exerciseDetailProvider(exerciseId));

    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz Detayı')),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => AppErrorView(
          message: 'Egzersiz detayı yüklenemedi.',
          onRetry: () => ref.invalidate(exerciseDetailProvider(exerciseId)),
        ),
        data: (exercise) => exercise == null
            ? const _DetailNotFound()
            : _ExerciseDetailContent(exercise: exercise),
      ),
    );
  }
}

class _ExerciseDetailContent extends StatelessWidget {
  const _ExerciseDetailContent({required this.exercise});

  final ExerciseDetail exercise;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('exercise-detail-content'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _MediaHero(media: exercise.media),
        const SizedBox(height: 22),
        Text(
          exercise.name,
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Text(
          exercise.description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        _ExerciseInfoCard(exercise: exercise),
        const SizedBox(height: 14),
        _InstructionsCard(instructions: exercise.instructions),
      ],
    );
  }
}

class _MediaHero extends StatefulWidget {
  const _MediaHero({required this.media});

  final List<ExerciseMedia> media;

  @override
  State<_MediaHero> createState() => _MediaHeroState();
}

class _MediaHeroState extends State<_MediaHero> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (widget.media.isEmpty) {
      return AspectRatio(
        aspectRatio: 16 / 10,
        child: Container(
          key: const Key('exercise-media-empty'),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.fitness_center, size: 46, color: colors.primary),
              const SizedBox(height: 12),
              Text(
                'Bu hareket için henüz görsel bulunmuyor.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 16 / 10,
          child: PageView.builder(
            key: const Key('exercise-media-list'),
            itemCount: widget.media.length,
            onPageChanged: (value) => setState(() => _page = value),
            itemBuilder: (context, index) =>
                _MediaItem(media: widget.media[index]),
          ),
        ),
        if (widget.media.length > 1) ...[
          const SizedBox(height: 10),
          Row(
            key: const Key('exercise-media-page-indicator'),
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var index = 0; index < widget.media.length; index++)
                Container(
                  key: Key('exercise-media-dot-$index'),
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index == _page
                        ? colors.primary
                        : colors.outlineVariant,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _MediaItem extends StatelessWidget {
  const _MediaItem({required this.media});

  final ExerciseMedia media;

  @override
  Widget build(BuildContext context) {
    final uri = Uri.tryParse(media.url);
    final isNetworkMedia =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;

    return ClipRRect(
      key: Key('exercise-media-${media.id}'),
      borderRadius: BorderRadius.circular(8),
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        child: switch (media.mediaType) {
          'image' || 'gif' when isNetworkMedia => Image.network(
            media.url,
            fit: BoxFit.contain,
            width: double.infinity,
            gaplessPlayback: true,
            loadingBuilder: (context, child, loadingProgress) =>
                loadingProgress == null
                ? child
                : const Center(child: CircularProgressIndicator()),
            errorBuilder: (context, error, stackTrace) =>
                _MediaPlaceholder(mediaType: media.mediaType),
          ),
          'video' => const _MediaPlaceholder(mediaType: 'video'),
          _ => _MediaPlaceholder(mediaType: media.mediaType),
        },
      ),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder({required this.mediaType});

  final String mediaType;

  @override
  Widget build(BuildContext context) {
    final (icon, label) = switch (mediaType) {
      'gif' => (Icons.gif_box_outlined, 'GIF'),
      'video' => (Icons.play_circle_outline, 'Video'),
      'image' => (Icons.image_outlined, 'Görsel'),
      _ => (Icons.insert_drive_file_outlined, 'Medya'),
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }
}

class _ExerciseInfoCard extends StatelessWidget {
  const _ExerciseInfoCard({required this.exercise});

  final ExerciseDetail exercise;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      key: const Key('exercise-info-card'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 2),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.adjust,
            label: 'Ana kas grubu',
            value: exercise.primaryMuscleGroup,
          ),
          _DetailRow(
            icon: Icons.scatter_plot_outlined,
            label: 'İkincil kas grupları',
            value: exercise.secondaryMuscleGroups.isEmpty
                ? 'Yok'
                : exercise.secondaryMuscleGroups.join(' • '),
          ),
          _DetailRow(
            icon: Icons.fitness_center,
            label: 'Ekipman',
            value: exercise.equipment,
          ),
          _DetailRow(
            icon: Icons.category_outlined,
            label: 'Egzersiz tipi',
            value: exerciseTypeLabel(exercise.exerciseType),
          ),
          _DetailRow(
            icon: Icons.signal_cellular_alt,
            label: 'Seviye',
            value: exerciseDifficultyLabel(exercise.difficulty),
            isStatus: true,
          ),
        ],
      ),
    );
  }
}

class _InstructionsCard extends StatelessWidget {
  const _InstructionsCard({required this.instructions});

  final List<String>? instructions;

  @override
  Widget build(BuildContext context) {
    final steps = instructions ?? const <String>[];
    final colors = Theme.of(context).colorScheme;

    return Container(
      key: const Key('exercise-instructions-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Nasıl Yapılır?',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          if (steps.isEmpty)
            Text(
              'Bu hareket için henüz talimat eklenmemiş.',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            )
          else
            for (var index = 0; index < steps.length; index++)
              _InstructionStep(
                number: index + 1,
                instruction: steps[index],
                isLast: index == steps.length - 1,
              ),
        ],
      ),
    );
  }
}

class _InstructionStep extends StatelessWidget {
  const _InstructionStep({
    required this.number,
    required this.instruction,
    required this.isLast,
  });

  final int number;
  final String instruction;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            key: Key('exercise-instruction-number-$number'),
            radius: 15,
            backgroundColor: colors.primary,
            child: Text(
              '$number',
              style: TextStyle(
                color: colors.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                instruction,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(height: 1.4),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isStatus = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isStatus;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final valueStyle = Theme.of(context).textTheme.bodyLarge?.copyWith(
      color: colors.primary,
      fontWeight: FontWeight.w700,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Icon(icon, size: 24, color: colors.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                if (isStatus)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(value, style: valueStyle),
                  )
                else
                  Text(value, style: valueStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailNotFound extends StatelessWidget {
  const _DetailNotFound();

  @override
  Widget build(BuildContext context) {
    return const Center(
      key: Key('exercise-detail-not-found'),
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: 42),
            SizedBox(height: 12),
            Text(
              'Egzersiz bulunamadı.',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

String exerciseTypeLabel(String value) => switch (value) {
  'strength' => 'Kuvvet',
  'cardio' => 'Kardiyo',
  'mobility' => 'Mobilite',
  _ => value,
};

String exerciseDifficultyLabel(String? value) => switch (value) {
  'beginner' => 'Başlangıç',
  'intermediate' => 'Orta',
  'advanced' => 'İleri',
  null || '' => 'Belirtilmemiş',
  _ => value,
};
