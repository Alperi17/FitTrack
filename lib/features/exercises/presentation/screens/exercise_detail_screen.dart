import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:flutter/material.dart';

class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise});

  final ExerciseCatalogItem exercise;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz detayı')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            height: 140,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.fitness_center, size: 52),
          ),
          const SizedBox(height: 20),
          Text(
            exercise.name,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Text(
            exercise.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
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
                : exercise.secondaryMuscleGroups.join(', '),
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
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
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
