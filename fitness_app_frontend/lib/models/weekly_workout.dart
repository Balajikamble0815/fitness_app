class WeeklyWorkout {
  final String day;
  final int count;
  final int caloriesBurned;
  final int durationMinutes;

  WeeklyWorkout({
    required this.day,
    required this.count,
    required this.caloriesBurned,
    required this.durationMinutes,
  });

  factory WeeklyWorkout.fromJson(Map<String, dynamic> json) {
    return WeeklyWorkout(
      day: json["day"] ?? "",
      count: json["count"] ?? 0,
      caloriesBurned: json["caloriesBurned"] ?? 0,
      durationMinutes: json["durationMinutes"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "day": day,
      "count": count,
      "caloriesBurned": caloriesBurned,
      "durationMinutes": durationMinutes,
    };
  }
}