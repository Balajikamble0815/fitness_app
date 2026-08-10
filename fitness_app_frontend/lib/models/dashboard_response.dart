class DashboardResponse {
  final String fullName;
  final double height;
  final double weight;
  final double bmi;
  final int workoutDays;
  final int waterToday;
  final int caloriesBurned;
  final int todaySteps;


  DashboardResponse({
    required this.fullName,
    required this.height,
    required this.weight,
    required this.bmi,
    required this.workoutDays,
    required this.waterToday,
    required this.caloriesBurned,
    required this.todaySteps,
  });

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      fullName: json["fullName"],
      height: (json["height"] as num).toDouble(),
      weight: (json["weight"] as num).toDouble(),
      bmi: (json["bmi"] as num).toDouble(),
      workoutDays: json["workoutDays"],
      waterToday: json["waterToday"],
      caloriesBurned: json["caloriesBurned"],
      todaySteps: json["todaySteps"] ?? 0,
    );
  }
}