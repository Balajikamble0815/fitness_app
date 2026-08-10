import 'water_intake.dart';

class TodayWater {
  final int goalML;
  final int consumedML;
  final int remainingML;
  final double percentage;
  final int totalEntries;
  final List<WaterIntake> intakes;

  TodayWater({
    required this.goalML,
    required this.consumedML,
    required this.remainingML,
    required this.percentage,
    required this.totalEntries,
    required this.intakes,
  });

  factory TodayWater.fromJson(Map<String, dynamic> json) {
    return TodayWater(
      goalML: json["goalML"] ?? 0,
      consumedML: json["consumedML"] ?? 0,
      remainingML: json["remainingML"] ?? 0,
      percentage: (json["percentage"] ?? 0).toDouble(),
      totalEntries: json["totalEntries"] ?? 0,
      intakes: (json["intakes"] as List<dynamic>? ?? [])
          .map((e) => WaterIntake.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "goalML": goalML,
      "consumedML": consumedML,
      "remainingML": remainingML,
      "percentage": percentage,
      "totalEntries": totalEntries,
      "intakes": intakes.map((e) => e.toJson()).toList(),
    };
  }

  bool get goalCompleted => consumedML >= goalML;

  double get progress => goalML == 0 ? 0 : consumedML / goalML;
}