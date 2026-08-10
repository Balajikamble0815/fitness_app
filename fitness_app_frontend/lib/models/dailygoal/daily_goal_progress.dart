class DailyGoalProgress {
  //----------------------------------------------------------
  // Calories
  //----------------------------------------------------------

  final int caloriesGoal;
  final int caloriesConsumed;
  final int remainingCalories;
  final double caloriesProgress;

  //----------------------------------------------------------
  // Water
  //----------------------------------------------------------

  final int waterGoal;
  final int waterConsumed;
  final double waterProgress;

  //----------------------------------------------------------
  // Steps
  //----------------------------------------------------------

  final int stepsGoal;
  final int stepsCompleted;
  final double stepsProgress;

  //----------------------------------------------------------
  // Workout
  //----------------------------------------------------------

  final int workoutMinutesGoal;
  final int workoutMinutesCompleted;
  final double workoutProgress;

  //----------------------------------------------------------
  // Nutrition
  //----------------------------------------------------------

  final double proteinGoal;
  final double proteinConsumed;
  final double proteinProgress;

  final double carbsGoal;
  final double carbsConsumed;
  final double carbsProgress;

  final double fatGoal;
  final double fatConsumed;
  final double fatProgress;

  DailyGoalProgress({
    required this.caloriesGoal,
    required this.caloriesConsumed,
    required this.remainingCalories,
    required this.caloriesProgress,
    required this.waterGoal,
    required this.waterConsumed,
    required this.waterProgress,
    required this.stepsGoal,
    required this.stepsCompleted,
    required this.stepsProgress,
    required this.workoutMinutesGoal,
    required this.workoutMinutesCompleted,
    required this.workoutProgress,
    required this.proteinGoal,
    required this.proteinConsumed,
    required this.proteinProgress,
    required this.carbsGoal,
    required this.carbsConsumed,
    required this.carbsProgress,
    required this.fatGoal,
    required this.fatConsumed,
    required this.fatProgress,
  });

  factory DailyGoalProgress.fromJson(Map<String, dynamic> json) {
    return DailyGoalProgress(
      //----------------------------------------------------------
      // Calories
      //----------------------------------------------------------

      caloriesGoal: json["caloriesGoal"],
      caloriesConsumed: json["caloriesConsumed"],
      remainingCalories: json["remainingCalories"],
      caloriesProgress:
          (json["caloriesProgress"] as num).toDouble(),

      //----------------------------------------------------------
      // Water
      //----------------------------------------------------------

      waterGoal: json["waterGoal"],
      waterConsumed: json["waterConsumed"],
      waterProgress:
          (json["waterProgress"] as num).toDouble(),

      //----------------------------------------------------------
      // Steps
      //----------------------------------------------------------

      stepsGoal: json["stepsGoal"],
      stepsCompleted: json["stepsCompleted"],
      stepsProgress:
          (json["stepsProgress"] as num).toDouble(),

      //----------------------------------------------------------
      // Workout
      //----------------------------------------------------------

      workoutMinutesGoal: json["workoutMinutesGoal"],
      workoutMinutesCompleted:
          json["workoutMinutesCompleted"],
      workoutProgress:
          (json["workoutProgress"] as num).toDouble(),

      //----------------------------------------------------------
      // Protein
      //----------------------------------------------------------

      proteinGoal:
          (json["proteinGoal"] as num).toDouble(),
      proteinConsumed:
          (json["proteinConsumed"] as num).toDouble(),
      proteinProgress:
          (json["proteinProgress"] as num).toDouble(),

      //----------------------------------------------------------
      // Carbs
      //----------------------------------------------------------

      carbsGoal:
          (json["carbsGoal"] as num).toDouble(),
      carbsConsumed:
          (json["carbsConsumed"] as num).toDouble(),
      carbsProgress:
          (json["carbsProgress"] as num).toDouble(),

      //----------------------------------------------------------
      // Fat
      //----------------------------------------------------------

      fatGoal:
          (json["fatGoal"] as num).toDouble(),
      fatConsumed:
          (json["fatConsumed"] as num).toDouble(),
      fatProgress:
          (json["fatProgress"] as num).toDouble(),
    );
  }
}