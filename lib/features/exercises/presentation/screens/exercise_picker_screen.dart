import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/presentation/widgets/exercise_catalog_content.dart';
import 'package:flutter/material.dart';

class ExercisePickerScreen extends StatelessWidget {
  const ExercisePickerScreen({super.key});

  static Future<ExerciseCatalogItem?> show(BuildContext context) {
    return Navigator.of(context).push<ExerciseCatalogItem>(
      MaterialPageRoute<ExerciseCatalogItem>(
        builder: (context) => const ExercisePickerScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz seç')),
      body: ExerciseCatalogContent(
        selectionLabel: 'Seç',
        onExerciseTap: (exercise) => Navigator.of(context).pop(exercise),
      ),
    );
  }
}
