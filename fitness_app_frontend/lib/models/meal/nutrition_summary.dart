class NutritionSummary {
  final int goalCalories;

  final int consumedCalories;

  final int remainingCalories;

  final double protein;

  final double carbs;

  final double fat;

  final double fiber;

  final int breakfastCount;

  final int lunchCount;

  final int dinnerCount;

  final int snacksCount;

  final double caloriesProgress;

  NutritionSummary({
    required this.goalCalories,
    required this.consumedCalories,
    required this.remainingCalories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.breakfastCount,
    required this.lunchCount,
    required this.dinnerCount,
    required this.snacksCount,
    required this.caloriesProgress,
  });

  factory NutritionSummary.fromJson(Map<String, dynamic> json) {
    return NutritionSummary(
      goalCalories: json["goalCalories"],
      consumedCalories: json["consumedCalories"],
      remainingCalories: json["remainingCalories"],
      protein: (json["protein"] as num).toDouble(),
      carbs: (json["carbs"] as num).toDouble(),
      fat: (json["fat"] as num).toDouble(),
      fiber: (json["fiber"] as num).toDouble(),
      breakfastCount: json["breakfastCount"],
      lunchCount: json["lunchCount"],
      dinnerCount: json["dinnerCount"],
      snacksCount: json["snacksCount"],
      caloriesProgress: (json["caloriesProgress"] as num).toDouble(),
    );
  }
}