class StepResponse {
  final String id;
  final int stepCount;
  final double distanceKm;
  final double caloriesBurned;
  final int goal;
  final double progress;
  final bool goalCompleted;
  final DateTime recordedAt;
  final DateTime createdAt;

  StepResponse({
    required this.id,
    required this.stepCount,
    required this.distanceKm,
    required this.caloriesBurned,
    required this.goal,
    required this.progress,
    required this.goalCompleted,
    required this.recordedAt,
    required this.createdAt,
  });

  factory StepResponse.fromJson(Map<String, dynamic> json) {
    return StepResponse(
      id: json["id"] ?? "",
      stepCount: json["stepCount"] ?? 0,
      distanceKm: (json["distanceKm"] ?? 0).toDouble(),
      caloriesBurned:
          (json["caloriesBurned"] ?? 0).toDouble(),
      goal: json["goal"] ?? 10000,
      progress: (json["progress"] ?? 0).toDouble(),
      goalCompleted:
          json["goalCompleted"] ?? false,
      recordedAt:
          DateTime.parse(json["recordedAt"]),
      createdAt:
          DateTime.parse(json["createdAt"]),
    );
  }
}