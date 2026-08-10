import 'workout_exercise.dart';

class WorkoutDetails {
  final String id;
  final String workoutName;
  final String workoutCategory;
  final DateTime workoutDate;
  final DateTime startTime;
  final DateTime? endTime;
  final int durationMinutes;
  final int totalCaloriesBurned;
  final int totalExercises;
  final String status;
  final String? notes;
  final List<WorkoutExercise> exercises;

  WorkoutDetails({
    required this.id,
    required this.workoutName,
    required this.workoutCategory,
    required this.workoutDate,
    required this.startTime,
    this.endTime,
    required this.durationMinutes,
    required this.totalCaloriesBurned,
    required this.totalExercises,
    required this.status,
    this.notes,
    required this.exercises,
  });

  factory WorkoutDetails.fromJson(Map<String, dynamic> json) {
    return WorkoutDetails(
      id: json["id"],
      workoutName: json["workoutName"],
      workoutCategory: json["workoutCategory"],
      workoutDate: DateTime.parse(json["workoutDate"]),
      startTime: DateTime.parse(json["startTime"]),
      endTime:
          json["endTime"] != null ? DateTime.parse(json["endTime"]) : null,
      durationMinutes: json["durationMinutes"],
      totalCaloriesBurned: json["totalCaloriesBurned"],
      totalExercises: json["totalExercises"],
      status: json["status"],
      notes: json["notes"],
      exercises: (json["exercises"] as List)
          .map((e) => WorkoutExercise.fromJson(e))
          .toList(),
    );
  }
}