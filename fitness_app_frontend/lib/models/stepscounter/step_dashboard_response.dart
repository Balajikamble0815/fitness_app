class StepDashboardResponse {
  final int todaySteps;
  final int goal;
  final double progress;
  final bool goalCompleted;

  final double distanceKm;
  final double caloriesBurned;

  final double weeklyAverageSteps;
  final double monthlyAverageSteps;

  final int highestSteps;
  final int currentStepStreak;
  final int longestStepStreak;

  StepDashboardResponse({
    required this.todaySteps,
    required this.goal,
    required this.progress,
    required this.goalCompleted,
    required this.distanceKm,
    required this.caloriesBurned,
    required this.weeklyAverageSteps,
    required this.monthlyAverageSteps,
    required this.highestSteps,
    required this.currentStepStreak,
    required this.longestStepStreak,
  });

  factory StepDashboardResponse.fromJson(
      Map<String, dynamic> json) {
    return StepDashboardResponse(
      todaySteps: json["todaySteps"] ?? 0,
      goal: json["goal"] ?? 10000,
      progress: (json["progress"] ?? 0).toDouble(),
      goalCompleted: json["goalCompleted"] ?? false,
      distanceKm: (json["distanceKm"] ?? 0).toDouble(),
      caloriesBurned: (json["caloriesBurned"] ?? 0).toDouble(),
      weeklyAverageSteps:
          (json["weeklyAverageSteps"] ?? 0).toDouble(),
      monthlyAverageSteps:
          (json["monthlyAverageSteps"] ?? 0).toDouble(),
      highestSteps: json["highestSteps"] ?? 0,
      currentStepStreak:
          json["currentStepStreak"] ?? 0,
      longestStepStreak:
          json["longestStepStreak"] ?? 0,
    );
  }
}