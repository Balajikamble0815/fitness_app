class MeditationStats {
  //----------------------------------------------------------
  // Today
  //----------------------------------------------------------

  final int todayMinutes;

  final int todaySessions;

  //----------------------------------------------------------
  // Overall
  //----------------------------------------------------------

  final int totalMinutes;

  final int totalSessions;

  //----------------------------------------------------------
  // Streak
  //----------------------------------------------------------

  final int currentStreak;

  final int longestStreak;

  //----------------------------------------------------------
  // Calories
  //----------------------------------------------------------

  final int totalCaloriesBurned;

  //----------------------------------------------------------
  // Completion
  //----------------------------------------------------------

  final double completionRate;

  MeditationStats({
    required this.todayMinutes,
    required this.todaySessions,
    required this.totalMinutes,
    required this.totalSessions,
    required this.currentStreak,
    required this.longestStreak,
    required this.totalCaloriesBurned,
    required this.completionRate,
  });

  factory MeditationStats.fromJson(
      Map<String, dynamic> json) {
    return MeditationStats(
      todayMinutes: json["todayMinutes"],

      todaySessions: json["todaySessions"],

      totalMinutes: json["totalMinutes"],

      totalSessions: json["totalSessions"],

      currentStreak: json["currentStreak"],

      longestStreak: json["longestStreak"],

      totalCaloriesBurned:
          json["totalCaloriesBurned"],

      completionRate:
          (json["completionRate"] as num)
              .toDouble(),
    );
  }
}