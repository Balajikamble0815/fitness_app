class CreateWaterIntakeRequest {
  final int amountML;
  final String? notes;
  final DateTime? intakeTime;

  CreateWaterIntakeRequest({
    required this.amountML,
    this.notes,
    this.intakeTime,
  });

  Map<String, dynamic> toJson() {
    return {
      "amountML": amountML,
      "notes": notes,
      "intakeTime": intakeTime?.toIso8601String(),
    };
  }
}