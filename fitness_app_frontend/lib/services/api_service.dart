import 'dart:convert';

import 'package:fitness_app/models/calories_chart_response.dart';
import 'package:fitness_app/models/charts_dashboard_response.dart';
import 'package:fitness_app/models/progress_response.dart';
import 'package:fitness_app/models/stepscounter/step_dashboard_response.dart';
import 'package:fitness_app/models/stepscounter/step_history_response.dart';
import 'package:fitness_app/models/stepscounter/step_response.dart';
import 'package:fitness_app/models/water_chart_response.dart';
import 'package:fitness_app/models/weight_chart_response.dart';
import 'package:fitness_app/models/workout_chart_response.dart';
import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/dashboard_response.dart';
import '../models/profile_response.dart';
import '../models/update_profile_request.dart';
import '../models/workout_category.dart';
import '../models/exercise.dart';
import '../models/start_workout_request.dart';
import '../models/start_workout_response.dart';
import '../models/add_workout_exercise_request.dart';
import '../models/workout_history.dart';
import '../models/workout_details.dart';
import '../models/create_water_intake_request.dart';
import '../models/today_water.dart';
import '../models/water_history.dart';

import '../models/weight_dashboard_response.dart';
import '../models/weight_history_response.dart';
import '../models/weight_response.dart';
import '../models/streak/streak_dashboard_response.dart';
import '../models/streak/streak_history_response.dart';
import '../models/streak/streak_response.dart';
class ApiService {
  Future<bool> register(RegisterRequest request) async {
    try {
      print("========== REQUEST ==========");
      print(request.toJson());

      final response = await http.post(
        Uri.parse(ApiConstants.register),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(request.toJson()),
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("API ERROR: $e");
      rethrow;
    }
  }

  Future<String?> login(LoginRequest request) async {
    try {
      print("========== LOGIN REQUEST ==========");
      print("URL: ${ApiConstants.login}");
      print("Request:");
      print(jsonEncode(request.toJson()));

      final response = await http.post(
        Uri.parse(ApiConstants.login),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(request.toJson()),
      );

      print("========== LOGIN RESPONSE ==========");
      print("Status Code: ${response.statusCode}");
      print("Headers: ${response.headers}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        print("Login Success");
        print("Token: ${data["data"]["token"]}");

        return data["data"]["token"];
      } else {
        print("Login Failed");
        return null;
      }
    } catch (e, stackTrace) {
      print("========== LOGIN ERROR ==========");
      print(e);
      print(stackTrace);

      return null;
    }
  }

 Future<DashboardResponse> getDashboard() async {
  final prefs = await SharedPreferences.getInstance();

  final token = prefs.getString("token");

  final response = await http.get(
    Uri.parse(ApiConstants.dashboard),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  print(response.statusCode);
  print(response.body);

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);

    return DashboardResponse.fromJson(json["data"]);
  }

  throw Exception(
    "Dashboard API failed: ${response.statusCode}\n${response.body}",
  );
}
  //======================================================
  // GET PROFILE
  //======================================================

  Future<ProfileResponse?> getProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== GET PROFILE ==========");
      print("Token: $token");

      final response = await http.get(
        Uri.parse(ApiConstants.profile),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        return ProfileResponse.fromJson(data["data"]);
      }

      return null;
    } catch (e) {
      print("GET PROFILE ERROR: $e");
      return null;
    }
  }

  //======================================================
  // UPDATE PROFILE
  //======================================================

  Future<bool> updateProfile(UpdateProfileRequest request) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== UPDATE PROFILE ==========");
      print(request.toJson());

      final response = await http.put(
        Uri.parse(ApiConstants.profile),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(request.toJson()),
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("UPDATE PROFILE ERROR: $e");
      return false;
    }
  }

  //======================================================
  // GET WORKOUT CATEGORIES
  //======================================================

  Future<List<WorkoutCategory>> getWorkoutCategories() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== GET WORKOUT CATEGORIES ==========");
      print("URL: ${ApiConstants.workoutCategory}");
      print("TOKEN: $token");

      final response = await http.get(
        Uri.parse(ApiConstants.workoutCategory),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        List<dynamic> data = json["data"];

        return data.map((e) => WorkoutCategory.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print("GET WORKOUT CATEGORIES ERROR: $e");
      return [];
    }
  }
  //======================================================
  // GET EXERCISES BY CATEGORY
  //======================================================

  Future<List<Exercise>> getExercisesByCategory(int categoryId) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== GET EXERCISES ==========");
      print("Category Id: $categoryId");
      print("Token: $token");

      final response = await http.get(
        Uri.parse("${ApiConstants.exercise}/category/$categoryId"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        final List<dynamic> data = json["data"];

        return data.map((e) => Exercise.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print("========== GET EXERCISES ERROR ==========");
      print(e);
      return [];
    }
  }
  //======================================================
  // START WORKOUT
  //======================================================

  Future<StartWorkoutResponse?> startWorkout(
    StartWorkoutRequest request,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");
      print("========== START WORKOUT ==========");
      print("URL: ${ApiConstants.startWorkout}");
      print(jsonEncode(request.toJson()));
      final response = await http.post(
        Uri.parse(ApiConstants.startWorkout),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(request.toJson()),
      );

      print(response.body);
      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return StartWorkoutResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }
  //======================================================
  // ADD EXERCISE
  //======================================================

  Future<bool> addWorkoutExercise(AddWorkoutExerciseRequest request) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      final response = await http.post(
        Uri.parse(ApiConstants.addWorkoutExercise),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(request.toJson()),
      );

      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }
  //======================================================
  // FINISH WORKOUT
  //======================================================

  Future<bool> finishWorkout(String workoutId, String? notes) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      final response = await http.put(
        Uri.parse("${ApiConstants.finishWorkout}/$workoutId"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({"notes": notes}),
      );

      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }
  //======================================================
  // WORKOUT HISTORY
  //======================================================

  Future<List<WorkoutHistory>> getWorkoutHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse(ApiConstants.workoutHistory),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        final List data = json["data"];

        return data.map((e) => WorkoutHistory.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print(e);
      return [];
    }
  }
  //======================================================
  // WORKOUT DETAILS
  //======================================================

  Future<WorkoutDetails?> getWorkoutDetails(String workoutId) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse("${ApiConstants.workoutDetails}/$workoutId"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return WorkoutDetails.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }
  //======================================================
  // ADD WATER INTAKE
  //======================================================

  Future<bool> addWaterIntake(CreateWaterIntakeRequest request) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== ADD WATER ==========");
      print("URL: ${ApiConstants.waterIntake}");
      print("TOKEN: $token");
      print("REQUEST: ${jsonEncode(request.toJson())}");

      final response = await http.post(
        Uri.parse(ApiConstants.waterIntake),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode(request.toJson()),
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("========== ADD WATER ERROR ==========");
      print(e);
      return false;
    }
  }
  //======================================================
  // GET TODAY WATER
  //======================================================

  Future<TodayWater?> getTodayWater() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== GET TODAY WATER ==========");
      print("URL: ${ApiConstants.waterIntake}/today");
      print("TOKEN: $token");

      final response = await http.get(
        Uri.parse("${ApiConstants.waterIntake}/today"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return TodayWater.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print("========== GET TODAY WATER ERROR ==========");
      print(e);
      return null;
    }
  }
  //======================================================
  // GET WATER HISTORY
  //======================================================

  Future<List<WaterHistory>> getWaterHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== GET WATER HISTORY ==========");
      print("URL: ${ApiConstants.waterIntake}/history");
      print("TOKEN: $token");

      final response = await http.get(
        Uri.parse("${ApiConstants.waterIntake}/history"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        final List<dynamic> data = json["data"];

        return data.map((e) => WaterHistory.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print("========== GET WATER HISTORY ERROR ==========");
      print(e);
      return [];
    }
  }
  //======================================================
  // DELETE WATER INTAKE
  //======================================================

  Future<bool> deleteWaterIntake(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== DELETE WATER ==========");
      print("URL: ${ApiConstants.waterIntake}/$id");
      print("TOKEN: $token");

      final response = await http.delete(
        Uri.parse("${ApiConstants.waterIntake}/$id"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      return response.statusCode == 200;
    } catch (e) {
      print("========== DELETE WATER ERROR ==========");
      print(e);
      return false;
    }
  }
  //======================================================
  // GET PROGRESS
  //======================================================

  Future<ProgressResponse?> getProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      print("========== GET PROGRESS ==========");
      print("URL: ${ApiConstants.progress}");
      print("TOKEN: $token");

      final response = await http.get(
        Uri.parse(ApiConstants.progress),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("Status Code: ${response.statusCode}");
      print("Body: ${response.body}");

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return ProgressResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print("========== GET PROGRESS ERROR ==========");
      print(e);
      return null;
    }
  }

  Future<bool> addWeight({
    required double weight,
    required String notes,
    required DateTime recordedAt,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await http.post(
        Uri.parse(ApiConstants.weight),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "weight": weight,
          "notes": notes,
          "recordedAt": recordedAt.toIso8601String(),
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<WeightResponse?> getTodayWeight() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse("${ApiConstants.weight}/today"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        if (json["data"] == null) return null;

        return WeightResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<WeightHistoryResponse?> getWeightHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse("${ApiConstants.weight}/history"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return WeightHistoryResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<WeightDashboardResponse?> getWeightDashboard() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse("${ApiConstants.weight}/dashboard"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return WeightDashboardResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<bool> updateWeight({
    required String id,
    required double weight,
    required String notes,
    required DateTime recordedAt,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await http.put(
        Uri.parse("${ApiConstants.weight}/$id"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "weight": weight,
          "notes": notes,
          "recordedAt": recordedAt.toIso8601String(),
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<bool> deleteWeight(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await http.delete(
        Uri.parse("${ApiConstants.weight}/$id"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }

  Future<CaloriesChartResponse?> getCaloriesChart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse("${ApiConstants.chart}/calories"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return CaloriesChartResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<WorkoutChartResponse?> getWorkoutChart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse("${ApiConstants.chart}/workout"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return WorkoutChartResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<WaterChartResponse?> getWaterChart() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse("${ApiConstants.chart}/water"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return WaterChartResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<WeightChartResponse?> getWeightChart() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final token = prefs.getString("token");

      final response = await http.get(
        Uri.parse("${ApiConstants.chart}/weight"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );

      print("========== GET WEIGHT CHART ==========");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return WeightChartResponse.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }
  Future<ChartsDashboardResponse?> getChartsDashboard() async {
  try {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("${ApiConstants.chart}/dashboard"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print("========== GET CHART DASHBOARD ==========");
    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      return ChartsDashboardResponse.fromJson(json["data"]);
    }

    return null;
  } catch (e) {
    print(e);
    return null;
  }
}
Future<bool> syncSteps({
  required int stepCount,
  required double distanceKm,
  required double caloriesBurned,
  int goal = 10000,
}) async {
  try {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    final response = await http.post(
      Uri.parse("${ApiConstants.step}/sync"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "stepCount": stepCount,
        "distanceKm": distanceKm,
        "caloriesBurned": caloriesBurned,
        "goal": goal,
        "recordedAt": DateTime.now().toIso8601String(),
      }),
    );

    print("========== SYNC STEP ==========");
    print(response.statusCode);
    print(response.body);

    return response.statusCode == 200;
  } catch (e) {
    print(e);
    return false;
  }
}
Future<StepResponse?> getTodaySteps() async {
  try {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("${ApiConstants.step}/today"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      if (json["data"] == null) {
        return null;
      }

      return StepResponse.fromJson(json["data"]);
    }

    return null;
  } catch (e) {
    print(e);
    return null;
  }
}
Future<List<StepHistoryResponse>> getStepHistory() async {
  try {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("${ApiConstants.step}/history"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print(response.body);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      final List data = json["data"];

      return data
          .map((e) => StepHistoryResponse.fromJson(e))
          .toList();
    }

    return [];
  } catch (e) {
    print(e);
    return [];
  }
}
Future<StepDashboardResponse?> getStepDashboard() async {
  try {
    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("token");

    final response = await http.get(
      Uri.parse("${ApiConstants.step}/dashboard"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    print("========== STEP DASHBOARD ==========");
    print(response.statusCode);
    print(response.body);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      return StepDashboardResponse.fromJson(
        json["data"],
      );
    }

    return null;
  } catch (e) {
    print(e);
    return null;
  }
}
Future<StreakDashboardResponse> getStreakDashboard() async {
  final prefs = await SharedPreferences.getInstance();

  final token = prefs.getString("token");

  final response = await http.get(
    Uri.parse("${ApiConstants.baseUrl}/Streak/dashboard"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  print("========== STREAK DASHBOARD ==========");
  print(response.statusCode);
  print(response.body);

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);

    return StreakDashboardResponse.fromJson(
      json["data"],
    );
  }

  throw Exception("Failed to load streak dashboard");
}
Future<StreakResponse> getWorkoutStreak() async {
  final prefs = await SharedPreferences.getInstance();

  final token = prefs.getString("token");

  final response = await http.get(
    Uri.parse("${ApiConstants.baseUrl}/Streak/workout"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  print("========== WORKOUT STREAK ==========");
  print(response.statusCode);
  print(response.body);

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);

    return StreakResponse.fromJson(
      json["data"],
    );
  }

  throw Exception("Failed to load workout streak");
}
Future<StreakResponse> getWaterStreak() async {
  final prefs = await SharedPreferences.getInstance();

  final token = prefs.getString("token");

  final response = await http.get(
    Uri.parse("${ApiConstants.baseUrl}/Streak/water"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  print("========== WATER STREAK ==========");
  print(response.statusCode);
  print(response.body);

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);

    return StreakResponse.fromJson(
      json["data"],
    );
  }

  throw Exception("Failed to load water streak");
}
Future<StreakResponse> getWeightStreak() async {
  final prefs = await SharedPreferences.getInstance();

  final token = prefs.getString("token");

  final response = await http.get(
    Uri.parse("${ApiConstants.baseUrl}/Streak/weight"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  print("========== WEIGHT STREAK ==========");
  print(response.statusCode);
  print(response.body);

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);

    return StreakResponse.fromJson(
      json["data"],
    );
  }

  throw Exception("Failed to load weight streak");
}
Future<StreakResponse> getStepStreak() async {
  final prefs = await SharedPreferences.getInstance();

  final token = prefs.getString("token");

  final response = await http.get(
    Uri.parse("${ApiConstants.baseUrl}/Streak/steps"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  print("========== STEP STREAK ==========");
  print(response.statusCode);
  print(response.body);

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);

    return StreakResponse.fromJson(
      json["data"],
    );
  }

  throw Exception("Failed to load step streak");
}
Future<List<StreakHistoryResponse>> getStreakHistory() async {
  final prefs = await SharedPreferences.getInstance();

  final token = prefs.getString("token");

  final response = await http.get(
    Uri.parse("${ApiConstants.baseUrl}/Streak/history"),
    headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    },
  );

  print("========== STREAK HISTORY ==========");
  print(response.statusCode);
  print(response.body);

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);

    return (json["data"] as List)
        .map(
          (e) => StreakHistoryResponse.fromJson(e),
        )
        .toList();
  }

  throw Exception("Failed to load streak history");
}
}
