class ChartsDashboardResponse {
  final double currentWeight;
  final double currentBMI;
  final int totalWorkouts;
  final int totalCalories;
  final int totalWater;
  final int workoutDays;

  ChartsDashboardResponse({
    required this.currentWeight,
    required this.currentBMI,
    required this.totalWorkouts,
    required this.totalCalories,
    required this.totalWater,
    required this.workoutDays,
  });

  factory ChartsDashboardResponse.fromJson(
      Map<String, dynamic> json) {
    return ChartsDashboardResponse(
      currentWeight: (json["currentWeight"] ?? 0).toDouble(),
      currentBMI: (json["currentBMI"] ?? 0).toDouble(),
      totalWorkouts: json["totalWorkouts"] ?? 0,
      totalCalories: json["totalCalories"] ?? 0,
      totalWater: json["totalWater"] ?? 0,
      workoutDays: json["workoutDays"] ?? 0,
    );
  }
}