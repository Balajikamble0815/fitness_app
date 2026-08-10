import 'recent_workout.dart';
import 'weekly_workout.dart';

class ProgressResponse {
  //------------------------------------------------------
  // User Information
  //------------------------------------------------------

  final double currentWeight;
  final double height;
  final double bmi;

  //------------------------------------------------------
  // Workout Statistics
  //------------------------------------------------------

  final int totalWorkoutDays;
  final int totalWorkouts;
  final int totalCaloriesBurned;
  final int averageWorkoutDuration;

  //------------------------------------------------------
  // Water Statistics
  //------------------------------------------------------

  final int totalWaterIntake;
  final int todayWaterIntake;

  //------------------------------------------------------
  // Weekly Activity
  //------------------------------------------------------

  final List<WeeklyWorkout> weeklyWorkouts;

  //------------------------------------------------------
  // Recent Workouts
  //------------------------------------------------------

  final List<RecentWorkout> recentWorkouts;

  ProgressResponse({
    required this.currentWeight,
    required this.height,
    required this.bmi,
    required this.totalWorkoutDays,
    required this.totalWorkouts,
    required this.totalCaloriesBurned,
    required this.averageWorkoutDuration,
    required this.totalWaterIntake,
    required this.todayWaterIntake,
    required this.weeklyWorkouts,
    required this.recentWorkouts,
  });

  factory ProgressResponse.fromJson(Map<String, dynamic> json) {
    return ProgressResponse(
      currentWeight: (json["currentWeight"] ?? 0).toDouble(),
      height: (json["height"] ?? 0).toDouble(),
      bmi: (json["bmi"] ?? 0).toDouble(),

      totalWorkoutDays: json["totalWorkoutDays"] ?? 0,
      totalWorkouts: json["totalWorkouts"] ?? 0,
      totalCaloriesBurned: json["totalCaloriesBurned"] ?? 0,
      averageWorkoutDuration: json["averageWorkoutDuration"] ?? 0,

      totalWaterIntake: json["totalWaterIntake"] ?? 0,
      todayWaterIntake: json["todayWaterIntake"] ?? 0,

      weeklyWorkouts: (json["weeklyWorkouts"] as List<dynamic>? ?? [])
          .map((e) => WeeklyWorkout.fromJson(e))
          .toList(),

      recentWorkouts: (json["recentWorkouts"] as List<dynamic>? ?? [])
          .map((e) => RecentWorkout.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "currentWeight": currentWeight,
      "height": height,
      "bmi": bmi,

      "totalWorkoutDays": totalWorkoutDays,
      "totalWorkouts": totalWorkouts,
      "totalCaloriesBurned": totalCaloriesBurned,
      "averageWorkoutDuration": averageWorkoutDuration,

      "totalWaterIntake": totalWaterIntake,
      "todayWaterIntake": todayWaterIntake,

      "weeklyWorkouts":
          weeklyWorkouts.map((e) => e.toJson()).toList(),

      "recentWorkouts":
          recentWorkouts.map((e) => e.toJson()).toList(),
    };
  }

  //------------------------------------------------------
  // Helper Getters
  //------------------------------------------------------

  double get totalWaterLiters => totalWaterIntake / 1000;

  double get todayWaterLiters => todayWaterIntake / 1000;
}