class StreakHistoryResponse {
  final DateTime date;

  final bool workoutCompleted;

  final bool waterGoalCompleted;

  final bool weightLogged;

  final bool stepGoalCompleted;

  final bool healthyDayCompleted;

  final int streakCount;

  StreakHistoryResponse({
    required this.date,
    required this.workoutCompleted,
    required this.waterGoalCompleted,
    required this.weightLogged,
    required this.stepGoalCompleted,
    required this.healthyDayCompleted,
    required this.streakCount,
  });

  factory StreakHistoryResponse.fromJson(
      Map<String, dynamic> json) {
    return StreakHistoryResponse(
      date: DateTime.parse(json["date"]),

      workoutCompleted:
          json["workoutCompleted"] ?? false,

      waterGoalCompleted:
          json["waterGoalCompleted"] ?? false,

      weightLogged:
          json["weightLogged"] ?? false,

      stepGoalCompleted:
          json["stepGoalCompleted"] ?? false,

      healthyDayCompleted:
          json["healthyDayCompleted"] ?? false,

      streakCount:
          json["streakCount"] ?? 0,
    );
  }
}