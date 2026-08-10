class MealDetail {
  final String id;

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

  final String? videoUrl;

  final bool isVegetarian;

  final bool isVegan;

  final List<MealIngredient> ingredients;

  final List<MealStep> steps;

  MealDetail({
    required this.id,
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
    this.videoUrl,
    required this.isVegetarian,
    required this.isVegan,
    required this.ingredients,
    required this.steps,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    return MealDetail(
      id: json["id"],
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
      videoUrl: json["videoUrl"],
      isVegetarian: json["isVegetarian"],
      isVegan: json["isVegan"],
      ingredients: (json["ingredients"] as List)
          .map((e) => MealIngredient.fromJson(e))
          .toList(),
      steps: (json["steps"] as List)
          .map((e) => MealStep.fromJson(e))
          .toList(),
    );
  }
}

class MealIngredient {
  final String ingredientName;

  final double quantity;

  final String unit;

  MealIngredient({
    required this.ingredientName,
    required this.quantity,
    required this.unit,
  });

  factory MealIngredient.fromJson(Map<String, dynamic> json) {
    return MealIngredient(
      ingredientName: json["ingredientName"],
      quantity: (json["quantity"] as num).toDouble(),
      unit: json["unit"],
    );
  }
}

class MealStep {
  final int stepNumber;

  final String instruction;

  final String? imageUrl;

  MealStep({
    required this.stepNumber,
    required this.instruction,
    this.imageUrl,
  });

  factory MealStep.fromJson(Map<String, dynamic> json) {
    return MealStep(
      stepNumber: json["stepNumber"],
      instruction: json["instruction"],
      imageUrl: json["imageUrl"],
    );
  }
}