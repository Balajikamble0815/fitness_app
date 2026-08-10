class Exercise {
  final int id;
  final int workoutCategoryId;
  final String workoutCategory;
  final String name;
  final String? description;
  final int sets;
  final int reps;
  final int durationMinutes;
  final int caloriesBurned;
  final String difficulty;
  final String? imageUrl;
  final String? videoUrl;
  final bool isActive;

  Exercise({
    required this.id,
    required this.workoutCategoryId,
    required this.workoutCategory,
    required this.name,
    this.description,
    required this.sets,
    required this.reps,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.difficulty,
    this.imageUrl,
    this.videoUrl,
    required this.isActive,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json["id"] ?? 0,
      workoutCategoryId: json["workoutCategoryId"] ?? 0,
      workoutCategory: json["workoutCategory"] ?? "",
      name: json["name"] ?? "",
      description: json["description"],
      sets: json["sets"] ?? 0,
      reps: json["reps"] ?? 0,
      durationMinutes: json["durationMinutes"] ?? 0,
      caloriesBurned: json["caloriesBurned"] ?? 0,
      difficulty: json["difficulty"] ?? "",
      imageUrl: json["imageUrl"],
      videoUrl: json["videoUrl"],
      isActive: json["isActive"] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "workoutCategoryId": workoutCategoryId,
      "workoutCategory": workoutCategory,
      "name": name,
      "description": description,
      "sets": sets,
      "reps": reps,
      "durationMinutes": durationMinutes,
      "caloriesBurned": caloriesBurned,
      "difficulty": difficulty,
      "imageUrl": imageUrl,
      "videoUrl": videoUrl,
      "isActive": isActive,
    };
  }

  @override
  String toString() {
    return '''
Exercise(
  id: $id,
  workoutCategoryId: $workoutCategoryId,
  workoutCategory: $workoutCategory,
  name: $name,
  description: $description,
  sets: $sets,
  reps: $reps,
  durationMinutes: $durationMinutes,
  caloriesBurned: $caloriesBurned,
  difficulty: $difficulty,
  imageUrl: $imageUrl,
  videoUrl: $videoUrl,
  isActive: $isActive
)
''';
  }
}