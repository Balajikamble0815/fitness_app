class GoalCategory {
  final int id;
  final String name;
  final String? description;
  final bool isActive;

  GoalCategory({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
  });

  factory GoalCategory.fromJson(Map<String, dynamic> json) {
    return GoalCategory(
      id: json["id"],
      name: json["name"],
      description: json["description"],
      isActive: json["isActive"],
    );
  }
}