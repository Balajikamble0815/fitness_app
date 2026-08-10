class WaterIntake {
  final String id;
  final int amountML;
  final String? notes;
  final DateTime intakeTime;
  final DateTime createdAt;

  WaterIntake({
    required this.id,
    required this.amountML,
    this.notes,
    required this.intakeTime,
    required this.createdAt,
  });

  factory WaterIntake.fromJson(Map<String, dynamic> json) {
    return WaterIntake(
      id: json["id"],
      amountML: json["amountML"],
      notes: json["notes"],
      intakeTime: DateTime.parse(json["intakeTime"]),
      createdAt: DateTime.parse(json["createdAt"]),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "amountML": amountML,
      "notes": notes,
      "intakeTime": intakeTime.toIso8601String(),
      "createdAt": createdAt.toIso8601String(),
    };
  }
}