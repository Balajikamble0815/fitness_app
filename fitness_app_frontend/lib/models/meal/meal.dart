class Meal {
  final String id;

  final int mealCategoryId;

  final int goalCategoryId;

  final String name;

  final String? description;

  final int calories;

  final double protein;

  final double carbs;

  final double fat;

  final double fiber;

  final String? servingSize;

  final int preparationTime;

  final String? imageUrl;

  final bool isVegetarian;

  final bool isVegan;

  Meal({
    required this.id,
    required this.mealCategoryId,
    required this.goalCategoryId,
    required this.name,
    this.description,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    this.servingSize,
    required this.preparationTime,
    this.imageUrl,
    required this.isVegetarian,
    required this.isVegan,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      id: json["id"],

      mealCategoryId: json["mealCategoryId"],

      goalCategoryId: json["goalCategoryId"],

      name: json["name"],

      description: json["description"],

      calories: json["calories"],

      protein: (json["protein"] as num).toDouble(),

      carbs: (json["carbs"] as num).toDouble(),

      fat: (json["fat"] as num).toDouble(),

      fiber: (json["fiber"] as num).toDouble(),

      servingSize: json["servingSize"],

      preparationTime: json["preparationTime"],

      imageUrl: json["imageUrl"],

      isVegetarian: json["isVegetarian"],

      isVegan: json["isVegan"],
    );
  }
}