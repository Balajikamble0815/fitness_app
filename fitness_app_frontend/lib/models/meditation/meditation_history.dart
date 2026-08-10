class MeditationHistory {
  //----------------------------------------------------------
  // Session
  //----------------------------------------------------------

  final String id;

  final int sessionType;

  final String? customTitle;

  //----------------------------------------------------------
  // Duration
  //----------------------------------------------------------

  final int durationMinutes;

  final int caloriesBurned;

  //----------------------------------------------------------
  // Status
  //----------------------------------------------------------

  final bool isCompleted;

  final bool isBreathingExercise;

  //----------------------------------------------------------
  // Date
  //----------------------------------------------------------

  final DateTime startedAt;

  final DateTime? completedAt;

  MeditationHistory({
    required this.id,
    required this.sessionType,
    this.customTitle,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.isCompleted,
    required this.isBreathingExercise,
    required this.startedAt,
    this.completedAt,
  });

  factory MeditationHistory.fromJson(
      Map<String, dynamic> json) {
    return MeditationHistory(
      id: json["id"],

      sessionType: json["sessionType"],

      customTitle: json["customTitle"],

      durationMinutes: json["durationMinutes"],

      caloriesBurned: json["caloriesBurned"],

      isCompleted: json["isCompleted"],

      isBreathingExercise:
          json["isBreathingExercise"],

      startedAt:
          DateTime.parse(json["startedAt"]),

      completedAt: json["completedAt"] == null
          ? null
          : DateTime.parse(json["completedAt"]),
    );
  }
}