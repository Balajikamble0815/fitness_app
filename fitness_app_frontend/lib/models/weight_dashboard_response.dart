class WeightDashboardResponse {
  final double currentWeight;
  final double goalWeight;
  final double height;
  final double bmi;

  final double weightRemaining;
  final double totalWeightChange;
  final double weeklyWeightChange;
  final double monthlyWeightChange;

  final double highestWeight;
  final double lowestWeight;

  final int totalEntries;

  final String trend;

  final DateTime? lastUpdated;

  WeightDashboardResponse({
    required this.currentWeight,
    required this.goalWeight,
    required this.height,
    required this.bmi,
    required this.weightRemaining,
    required this.totalWeightChange,
    required this.weeklyWeightChange,
    required this.monthlyWeightChange,
    required this.highestWeight,
    required this.lowestWeight,
    required this.totalEntries,
    required this.trend,
    required this.lastUpdated,
  });

  factory WeightDashboardResponse.fromJson(Map<String, dynamic> json) {
    return WeightDashboardResponse(
      currentWeight: (json['currentWeight'] ?? 0).toDouble(),
      goalWeight: (json['goalWeight'] ?? 0).toDouble(),
      height: (json['height'] ?? 0).toDouble(),
      bmi: (json['bmi'] ?? 0).toDouble(),

      weightRemaining: (json['weightRemaining'] ?? 0).toDouble(),
      totalWeightChange: (json['totalWeightChange'] ?? 0).toDouble(),
      weeklyWeightChange: (json['weeklyWeightChange'] ?? 0).toDouble(),
      monthlyWeightChange: (json['monthlyWeightChange'] ?? 0).toDouble(),

      highestWeight: (json['highestWeight'] ?? 0).toDouble(),
      lowestWeight: (json['lowestWeight'] ?? 0).toDouble(),

      totalEntries: json['totalEntries'] ?? 0,

      trend: json['trend'] ?? 'Maintained',

      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentWeight': currentWeight,
      'goalWeight': goalWeight,
      'height': height,
      'bmi': bmi,

      'weightRemaining': weightRemaining,
      'totalWeightChange': totalWeightChange,
      'weeklyWeightChange': weeklyWeightChange,
      'monthlyWeightChange': monthlyWeightChange,

      'highestWeight': highestWeight,
      'lowestWeight': lowestWeight,

      'totalEntries': totalEntries,

      'trend': trend,

      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }
}