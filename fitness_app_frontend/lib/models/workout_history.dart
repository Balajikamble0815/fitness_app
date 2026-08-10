class WorkoutHistory {
  final String id;
  final String workoutName;
  final String workoutCategory;
  final DateTime workoutDate;
  final int durationMinutes;
  final int totalCaloriesBurned;
  final int totalExercises;
  final String status;

  WorkoutHistory({
    required this.id,
    required this.workoutName,
    required this.workoutCategory,
    required this.workoutDate,
    required this.durationMinutes,
    required this.totalCaloriesBurned,
    required this.totalExercises,
    required this.status,
  });

  factory WorkoutHistory.fromJson(Map<String, dynamic> json) {
    return WorkoutHistory(
      id: json["id"],
      workoutName: json["workoutName"],
      workoutCategory: json["workoutCategory"],
      workoutDate: DateTime.parse(json["workoutDate"]),
      durationMinutes: json["durationMinutes"],
      totalCaloriesBurned: json["totalCaloriesBurned"],
      totalExercises: json["totalExercises"],
      status: json["status"],
    );
  }
}