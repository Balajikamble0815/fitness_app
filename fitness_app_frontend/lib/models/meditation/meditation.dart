class Meditation {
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
  // Time
  //----------------------------------------------------------

  final DateTime startedAt;

  final DateTime? completedAt;

  //----------------------------------------------------------
  // Status
  //----------------------------------------------------------

  final bool isCompleted;

  final bool isBreathingExercise;

  //----------------------------------------------------------
  // Notes
  //----------------------------------------------------------

  final String? notes;

  Meditation({
    required this.id,
    required this.sessionType,
    this.customTitle,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.startedAt,
    this.completedAt,
    required this.isCompleted,
    required this.isBreathingExercise,
    this.notes,
  });

  factory Meditation.fromJson(Map<String, dynamic> json) {
    return Meditation(
      id: json["id"],

      sessionType: json["sessionType"],

      customTitle: json["customTitle"],

      durationMinutes: json["durationMinutes"],

      caloriesBurned: json["caloriesBurned"],

      startedAt: DateTime.parse(json["startedAt"]),

      completedAt: json["completedAt"] == null
          ? null
          : DateTime.parse(json["completedAt"]),

      isCompleted: json["isCompleted"],

      isBreathingExercise: json["isBreathingExercise"],

      notes: json["notes"],
    );
  }
}