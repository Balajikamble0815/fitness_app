class ApiConstants {
  // static const String baseUrl = "http://192.168.1.44:5021/api";
  static const String baseUrl = "http://172.17.236.24:5021/api";
  

  //-------------------------------
  // Authentication
  //-------------------------------

  static const String register = "$baseUrl/Auth/register";
  static const String login = "$baseUrl/Auth/login";

  //-------------------------------
  // Dashboard
  //-------------------------------

  static const String dashboard = "$baseUrl/Dashboard";

  //-------------------------------
  // Profile
  //-------------------------------

  static const String profile = "$baseUrl/Profile";

  //-------------------------------
  // Workout Category
  //-------------------------------

  static const String workoutCategory = "$baseUrl/WorkoutCategory";

  //-------------------------------
  // Exercise
  //-------------------------------

  static const String exercise = "$baseUrl/Exercise";

  //-------------------------------
  // User Workout
  //-------------------------------

  static const String startWorkout = "$baseUrl/UserWorkout/start";

  static const String addWorkoutExercise = "$baseUrl/UserWorkout/add-exercise";

  static const String finishWorkout = "$baseUrl/UserWorkout/finish";

  static const String workoutHistory = "$baseUrl/UserWorkout/history";

  static const String workoutDetails = "$baseUrl/UserWorkout";
  static const String waterIntake = "$baseUrl/WaterIntake";

  //-----------------------------------------------
  // Progress
  //-----------------------------------------------

  static const String progress = "$baseUrl/Progress";
  static const String weight = "$baseUrl/Weight";
  static const String chart = "$baseUrl/Charts";
  static const String step = "$baseUrl/Step";
  static const String streak = "$baseUrl/Streak";
  static const String notification = "$baseUrl/Notification";
//-----------------------------------------------
// Meal
//-----------------------------------------------

static const String meal = "$baseUrl/Meal";
static const String mealCategory = "$baseUrl/MealCategory";
static const String goalCategory = "$baseUrl/GoalCategory";

//-----------------------------------------------
// User Meal
//-----------------------------------------------

static const String userMeal = "$baseUrl/UserMeal";
static const String nutritionSummary = "$baseUrl/UserMeal/summary";
//-----------------------------------------------
// Daily Goal
//-----------------------------------------------

static const String dailyGoal = "$baseUrl/DailyGoal";
//-----------------------------------------------
// Meditation
//-----------------------------------------------

static const String meditation = "$baseUrl/Meditation";
}
