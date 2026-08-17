class ExerciseMedia {
  const ExerciseMedia({
    required this.id,
    required this.exerciseId,
    required this.mediaType,
    required this.storagePath,
    required this.url,
    required this.thumbnailPath,
    required this.sortOrder,
    required this.isActive,
  });

  final String id;
  final String exerciseId;
  final String mediaType;
  final String storagePath;
  final String url;
  final String? thumbnailPath;
  final int sortOrder;
  final bool isActive;
}
