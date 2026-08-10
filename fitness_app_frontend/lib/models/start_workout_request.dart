class StartWorkoutRequest {
  final int workoutCategoryId;
  final String workoutName;
  final String? notes;

  StartWorkoutRequest({
    required this.workoutCategoryId,
    required this.workoutName,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      "workoutCategoryId": workoutCategoryId,
      "workoutName": workoutName,
      "notes": notes,
    };
  }
}