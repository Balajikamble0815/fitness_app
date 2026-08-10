class StreakResponse {
  final String title;

  final int currentStreak;

  final int longestStreak;

  final DateTime? lastCompletedDate;

  final bool isCompletedToday;

  final String icon;

  StreakResponse({
    required this.title,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastCompletedDate,
    required this.isCompletedToday,
    required this.icon,
  });

  factory StreakResponse.fromJson(
      Map<String, dynamic> json) {
    return StreakResponse(
      title: json["title"] ?? "",

      currentStreak:
          json["currentStreak"] ?? 0,

      longestStreak:
          json["longestStreak"] ?? 0,

      lastCompletedDate:
          json["lastCompletedDate"] == null
              ? null
              : DateTime.parse(
                  json["lastCompletedDate"]),

      isCompletedToday:
          json["isCompletedToday"] ?? false,

      icon: json["icon"] ?? "",
    );
  }
}