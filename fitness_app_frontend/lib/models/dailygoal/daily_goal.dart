class DailyGoal {
  final int id;

  final int caloriesGoal;
  final int stepsGoal;
  final int waterGoal;
  final int workoutMinutesGoal;

  final double proteinGoal;
  final double carbsGoal;
  final double fatGoal;

  final DateTime createdAt;
  final DateTime updatedAt;

  DailyGoal({
    required this.id,
    required this.caloriesGoal,
    required this.stepsGoal,
    required this.waterGoal,
    required this.workoutMinutesGoal,
    required this.proteinGoal,
    required this.carbsGoal,
    required this.fatGoal,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DailyGoal.fromJson(Map<String, dynamic> json) {
    return DailyGoal(
      id: json["id"],

      caloriesGoal: json["caloriesGoal"],
      stepsGoal: json["stepsGoal"],
      waterGoal: json["waterGoal"],
      workoutMinutesGoal: json["workoutMinutesGoal"],

      proteinGoal: (json["proteinGoal"] as num).toDouble(),
      carbsGoal: (json["carbsGoal"] as num).toDouble(),
      fatGoal: (json["fatGoal"] as num).toDouble(),

      createdAt: DateTime.parse(json["createdAt"]),
      updatedAt: DateTime.parse(json["updatedAt"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "caloriesGoal": caloriesGoal,
      "stepsGoal": stepsGoal,
      "waterGoal": waterGoal,
      "workoutMinutesGoal": workoutMinutesGoal,
      "proteinGoal": proteinGoal,
      "carbsGoal": carbsGoal,
      "fatGoal": fatGoal,
      "createdAt": createdAt.toIso8601String(),
      "updatedAt": updatedAt.toIso8601String(),
    };
  }
}