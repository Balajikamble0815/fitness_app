class MealCategory {
  final int id;
  final String name;
  final String? icon;
  final int displayOrder;
  final bool isActive;

  MealCategory({
    required this.id,
    required this.name,
    this.icon,
    required this.displayOrder,
    required this.isActive,
  });

  factory MealCategory.fromJson(Map<String, dynamic> json) {
    return MealCategory(
      id: json["id"],
      name: json["name"],
      icon: json["icon"],
      displayOrder: json["displayOrder"],
      isActive: json["isActive"],
    );
  }
}