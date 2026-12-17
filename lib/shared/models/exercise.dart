class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.description,
    required this.muscleGroup,
    required this.secondaryMuscles,
    required this.equipment,
    required this.difficulty,
    required this.type,
    required this.instructions,
    required this.commonMistakes,
    required this.tips,
    required this.breathing,
    this.imageUrl,
    this.videoUrl,
    this.animationAsset,
  });

  final String id;
  final String name;
  final String description;
  final String muscleGroup; // principal
  final List<String> secondaryMuscles;
  final String equipment; // Peso corporal, Mancuernas, Barra, etc.
  final String difficulty; // Principiante, Intermedio, Avanzado
  final String type; // Fuerza, Cardio, Movilidad, Estiramiento, Calentamiento
  final List<String> instructions;
  final List<String> commonMistakes;
  final List<String> tips;
  final String breathing;
  final String? imageUrl;
  final String? videoUrl;
  final String? animationAsset;

  String get equipmentLabel => equipment;
}
