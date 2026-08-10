class WorkoutCategory {
  final int id;
  final String name;
  final String? description;
  final String? imageUrl;
  final String color;
  final bool isActive;
  final int displayOrder;

  WorkoutCategory({
    required this.id,
    required this.name,
    this.description,
    this.imageUrl,
    required this.color,
    required this.isActive,
    required this.displayOrder,
  });

  factory WorkoutCategory.fromJson(Map<String, dynamic> json) {
    return WorkoutCategory(
      id: json["id"],
      name: json["name"] ?? "",
      description: json["description"],
      imageUrl: json["imageUrl"],
      color: json["color"] ?? "#4CAF50",
      isActive: json["isActive"] ?? true,
      displayOrder: json["displayOrder"] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "imageUrl": imageUrl,
      "color": color,
      "isActive": isActive,
      "displayOrder": displayOrder,
    };
  }
}