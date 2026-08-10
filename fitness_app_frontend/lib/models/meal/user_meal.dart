class UserMeal {
  final String id;

  final String mealId;

  final String mealName;

  final String mealCategory;

  final String goalCategory;

  final String? imageUrl;

  final double quantity;

  final int caloriesConsumed;

  final double protein;

  final double carbs;

  final double fat;

  final double fiber;

  final DateTime mealTime;

  final String? notes;

  UserMeal({
    required this.id,
    required this.mealId,
    required this.mealName,
    required this.mealCategory,
    required this.goalCategory,
    this.imageUrl,
    required this.quantity,
    required this.caloriesConsumed,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.mealTime,
    this.notes,
  });

  factory UserMeal.fromJson(Map<String, dynamic> json) {
    return UserMeal(
      id: json["id"],
      mealId: json["mealId"],
      mealName: json["mealName"],
      mealCategory: json["mealCategory"],
      goalCategory: json["goalCategory"],
      imageUrl: json["imageUrl"],
      quantity: (json["quantity"] as num).toDouble(),
      caloriesConsumed: json["caloriesConsumed"],
      protein: (json["protein"] as num).toDouble(),
      carbs: (json["carbs"] as num).toDouble(),
      fat: (json["fat"] as num).toDouble(),
      fiber: (json["fiber"] as num).toDouble(),
      mealTime: DateTime.parse(json["mealTime"]),
      notes: json["notes"],
    );
  }
}