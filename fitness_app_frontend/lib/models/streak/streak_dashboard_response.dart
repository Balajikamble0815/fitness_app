class StreakDashboardResponse {
  //--------------------------------------------------
  // Workout
  //--------------------------------------------------

  final int currentWorkoutStreak;

  final int longestWorkoutStreak;

  //--------------------------------------------------
  // Water
  //--------------------------------------------------

  final int currentWaterStreak;

  final int longestWaterStreak;

  //--------------------------------------------------
  // Weight
  //--------------------------------------------------

  final int currentWeightStreak;

  final int longestWeightStreak;

  //--------------------------------------------------
  // Steps
  //--------------------------------------------------

  final int currentStepStreak;

  final int longestStepStreak;

  //--------------------------------------------------
  // Overall
  //--------------------------------------------------

  final int totalActiveStreaks;

  final int bestStreak;

  //--------------------------------------------------
  // Today's Status
  //--------------------------------------------------

  final bool workoutCompletedToday;

  final bool waterCompletedToday;

  final bool weightLoggedToday;

  final bool stepGoalCompletedToday;

  StreakDashboardResponse({
    required this.currentWorkoutStreak,
    required this.longestWorkoutStreak,
    required this.currentWaterStreak,
    required this.longestWaterStreak,
    required this.currentWeightStreak,
    required this.longestWeightStreak,
    required this.currentStepStreak,
    required this.longestStepStreak,
    required this.totalActiveStreaks,
    required this.bestStreak,
    required this.workoutCompletedToday,
    required this.waterCompletedToday,
    required this.weightLoggedToday,
    required this.stepGoalCompletedToday,
  });

  factory StreakDashboardResponse.fromJson(
      Map<String, dynamic> json) {
    return StreakDashboardResponse(
      currentWorkoutStreak:
          json["currentWorkoutStreak"] ?? 0,

      longestWorkoutStreak:
          json["longestWorkoutStreak"] ?? 0,

      currentWaterStreak:
          json["currentWaterStreak"] ?? 0,

      longestWaterStreak:
          json["longestWaterStreak"] ?? 0,

      currentWeightStreak:
          json["currentWeightStreak"] ?? 0,

      longestWeightStreak:
          json["longestWeightStreak"] ?? 0,

      currentStepStreak:
          json["currentStepStreak"] ?? 0,

      longestStepStreak:
          json["longestStepStreak"] ?? 0,

      totalActiveStreaks:
          json["totalActiveStreaks"] ?? 0,

      bestStreak:
          json["bestStreak"] ?? 0,

      workoutCompletedToday:
          json["workoutCompletedToday"] ?? false,

      waterCompletedToday:
          json["waterCompletedToday"] ?? false,

      weightLoggedToday:
          json["weightLoggedToday"] ?? false,

      stepGoalCompletedToday:
          json["stepGoalCompletedToday"] ?? false,
    );
  }
}