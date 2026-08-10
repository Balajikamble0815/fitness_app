class WorkoutExercise {
  final String id;
  final int exerciseId;
  final String exerciseName;
  final int setsCompleted;
  final int repsCompleted;
  final double? weightUsed;
  final int durationMinutes;
  final int caloriesBurned;

  WorkoutExercise({
    required this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.setsCompleted,
    required this.repsCompleted,
    this.weightUsed,
    required this.durationMinutes,
    required this.caloriesBurned,
  });

  factory WorkoutExercise.fromJson(Map<String, dynamic> json) {
    return WorkoutExercise(
      id: json["id"],
      exerciseId: json["exerciseId"],
      exerciseName: json["exerciseName"],
      setsCompleted: json["setsCompleted"],
      repsCompleted: json["repsCompleted"],
      weightUsed: json["weightUsed"]?.toDouble(),
      durationMinutes: json["durationMinutes"],
      caloriesBurned: json["caloriesBurned"],
    );
  }
}