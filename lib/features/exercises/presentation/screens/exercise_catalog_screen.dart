import 'package:fittrack/features/exercises/presentation/screens/exercise_detail_screen.dart';
import 'package:fittrack/features/exercises/presentation/widgets/exercise_catalog_content.dart';
import 'package:flutter/material.dart';

class ExerciseCatalogScreen extends StatelessWidget {
  const ExerciseCatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Egzersiz kataloğu')),
      body: ExerciseCatalogContent(
        onExerciseTap: (exercise) => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => ExerciseDetailScreen(exerciseId: exercise.id),
          ),
        ),
      ),
    );
  }
}
