class AddWorkoutExerciseRequest {
  final String userWorkoutId;
  final int exerciseId;
  final int setsCompleted;
  final int repsCompleted;
  final double? weightUsed;
  final int durationMinutes;
  final int caloriesBurned;

  AddWorkoutExerciseRequest({
    required this.userWorkoutId,
    required this.exerciseId,
    required this.setsCompleted,
    required this.repsCompleted,
    this.weightUsed,
    required this.durationMinutes,
    required this.caloriesBurned,
  });

  Map<String, dynamic> toJson() {
    return {
      "userWorkoutId": userWorkoutId,
      "exerciseId": exerciseId,
      "setsCompleted": setsCompleted,
      "repsCompleted": repsCompleted,
      "weightUsed": weightUsed,
      "durationMinutes": durationMinutes,
      "caloriesBurned": caloriesBurned,
    };
  }
}