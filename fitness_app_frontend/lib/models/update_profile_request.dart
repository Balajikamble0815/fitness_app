class UpdateProfileRequest {
  String fullName;
  String gender;
  DateTime dateOfBirth;
  double height;
  double weight;
  double targetWeight;
  int dailyStepGoal;
  int dailyWaterGoal;
  int weeklyWorkoutGoal;
  int dailyCalorieGoal;
  String activityLevel;
  String? profileImage;

  UpdateProfileRequest({
    required this.fullName,
    required this.gender,
    required this.dateOfBirth,
    required this.height,
    required this.weight,
    required this.targetWeight,
    required this.dailyStepGoal,
    required this.dailyWaterGoal,
    required this.weeklyWorkoutGoal,
    required this.dailyCalorieGoal,
    required this.activityLevel,
    this.profileImage,
  });

  Map<String, dynamic> toJson() {
    return {
      "fullName": fullName,
      "gender": gender,
      "dateOfBirth": dateOfBirth.toIso8601String(),
      "height": height,
      "weight": weight,
      "targetWeight": targetWeight,
      "dailyStepGoal": dailyStepGoal,
      "dailyWaterGoal": dailyWaterGoal,
      "weeklyWorkoutGoal": weeklyWorkoutGoal,
      "dailyCalorieGoal": dailyCalorieGoal,
      "activityLevel": activityLevel,
      "profileImage": profileImage,
    };
  }
}