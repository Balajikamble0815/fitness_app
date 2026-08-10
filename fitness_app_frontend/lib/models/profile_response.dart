class ProfileResponse {
  final String id;
  final String fullName;
  final String email;
  final String? gender;
  final DateTime? dateOfBirth;
  final double? height;
  final double? weight;
  final double? targetWeight;
  final int dailyStepGoal;
  final int dailyWaterGoal;
  final int weeklyWorkoutGoal;
  final int dailyCalorieGoal;
  final String activityLevel;
  final String? profileImage;

  ProfileResponse({
    required this.id,
    required this.fullName,
    required this.email,
    this.gender,
    this.dateOfBirth,
    this.height,
    this.weight,
    this.targetWeight,
    required this.dailyStepGoal,
    required this.dailyWaterGoal,
    required this.weeklyWorkoutGoal,
    required this.dailyCalorieGoal,
    required this.activityLevel,
    this.profileImage,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      id: json["id"],
      fullName: json["fullName"],
      email: json["email"],
      gender: json["gender"],
      dateOfBirth: json["dateOfBirth"] != null
          ? DateTime.parse(json["dateOfBirth"])
          : null,
      height: json["height"] == null
          ? null
          : (json["height"] as num).toDouble(),
      weight: json["weight"] == null
          ? null
          : (json["weight"] as num).toDouble(),
      targetWeight: json["targetWeight"] == null
          ? null
          : (json["targetWeight"] as num).toDouble(),
      dailyStepGoal: json["dailyStepGoal"] ?? 10000,
      dailyWaterGoal: json["dailyWaterGoal"] ?? 3000,
      weeklyWorkoutGoal: json["weeklyWorkoutGoal"] ?? 5,
      dailyCalorieGoal: json["dailyCalorieGoal"] ?? 2000,
      activityLevel: json["activityLevel"] ?? "Moderate",
      profileImage: json["profileImage"],
    );
  }
}