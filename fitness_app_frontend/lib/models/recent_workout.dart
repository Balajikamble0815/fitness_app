class RecentWorkout {
  final String workoutId;
  final String workoutName;
  final String categoryName;
  final int durationMinutes;
  final int caloriesBurned;
  final int totalExercises;
  final String status;
  final DateTime workoutDate;
  final DateTime startTime;
  final DateTime? endTime;

  RecentWorkout({
    required this.workoutId,
    required this.workoutName,
    required this.categoryName,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.totalExercises,
    required this.status,
    required this.workoutDate,
    required this.startTime,
    this.endTime,
  });

  factory RecentWorkout.fromJson(Map<String, dynamic> json) {
    return RecentWorkout(
      workoutId: json["workoutId"] ?? "",
      workoutName: json["workoutName"] ?? "",
      categoryName: json["categoryName"] ?? "",
      durationMinutes: json["durationMinutes"] ?? 0,
      caloriesBurned: json["caloriesBurned"] ?? 0,
      totalExercises: json["totalExercises"] ?? 0,
      status: json["status"] ?? "",
      workoutDate: DateTime.parse(json["workoutDate"]),
      startTime: DateTime.parse(json["startTime"]),
      endTime: json["endTime"] != null
          ? DateTime.parse(json["endTime"])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "workoutId": workoutId,
      "workoutName": workoutName,
      "categoryName": categoryName,
      "durationMinutes": durationMinutes,
      "caloriesBurned": caloriesBurned,
      "totalExercises": totalExercises,
      "status": status,
      "workoutDate": workoutDate.toIso8601String(),
      "startTime": startTime.toIso8601String(),
      "endTime": endTime?.toIso8601String(),
    };
  }
}