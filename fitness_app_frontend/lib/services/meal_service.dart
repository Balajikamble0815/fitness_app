import 'dart:convert';

import 'package:fitness_app/models/meal/nutrition_summary.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_constants.dart';
import '../models/meal/goal_category.dart';
import '../models/meal/meal.dart';
import '../models/meal/meal_category.dart';
import '../models/meal/meal_detail.dart';
import '../models/meal/user_meal.dart';

class MealService {
  final String baseUrl = ApiConstants.baseUrl;

  //----------------------------------------------------------
  // Headers
  //----------------------------------------------------------

  Future<Map<String, String>> _headers() async {
final prefs = await SharedPreferences.getInstance();
final token = prefs.getString("token");

    return {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    };
  }

  //----------------------------------------------------------
  // Meal Categories
  //----------------------------------------------------------

  Future<List<MealCategory>> getMealCategories() async {
    final response = await http.get(
      Uri.parse("$baseUrl/MealCategory"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load meal categories");
    }

    final json = jsonDecode(response.body);

    return (json["data"] as List)
        .map((e) => MealCategory.fromJson(e))
        .toList();
  }

  //----------------------------------------------------------
  // Goal Categories
  //----------------------------------------------------------

  Future<List<GoalCategory>> getGoalCategories() async {
    final response = await http.get(
      Uri.parse("$baseUrl/GoalCategory"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load goal categories");
    }

    final json = jsonDecode(response.body);

    return (json["data"] as List)
        .map((e) => GoalCategory.fromJson(e))
        .toList();
  }

  //----------------------------------------------------------
  // Get All Meals
  //----------------------------------------------------------

  Future<List<Meal>> getMeals() async {
    final response = await http.get(
      Uri.parse("$baseUrl/Meal"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load meals");
    }

    final json = jsonDecode(response.body);

    return (json["data"] as List)
        .map((e) => Meal.fromJson(e))
        .toList();
  }

  //----------------------------------------------------------
  // Meals By Category
  //----------------------------------------------------------

  Future<List<Meal>> getMealsByCategory(int categoryId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/Meal/category/$categoryId"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load meals");
    }

    final json = jsonDecode(response.body);

    return (json["data"] as List)
        .map((e) => Meal.fromJson(e))
        .toList();
  }

  //----------------------------------------------------------
  // Meals By Goal
  //----------------------------------------------------------

  Future<List<Meal>> getMealsByGoal(int goalId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/Meal/goal/$goalId"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load meals");
    }

    final json = jsonDecode(response.body);

    return (json["data"] as List)
        .map((e) => Meal.fromJson(e))
        .toList();
  }

  //----------------------------------------------------------
  // Meal Detail
  //----------------------------------------------------------

  Future<MealDetail> getMealDetail(String mealId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/Meal/$mealId"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load meal");
    }

    final json = jsonDecode(response.body);

    return MealDetail.fromJson(json["data"]);
  }

  //----------------------------------------------------------
  // Log Meal
  //----------------------------------------------------------

  Future<void> logMeal({
    required String mealId,
    required double quantity,
    required DateTime mealTime,
    String? notes,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/UserMeal"),
      headers: await _headers(),
      body: jsonEncode({
        "mealId": mealId,
        "quantity": quantity,
        "mealTime": mealTime.toIso8601String(),
        "notes": notes,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception("Unable to log meal");
    }
  }

  //----------------------------------------------------------
  // Today's Meals
  //----------------------------------------------------------

  Future<List<UserMeal>> getTodayMeals() async {
    final response = await http.get(
      Uri.parse("$baseUrl/UserMeal/today"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load today's meals");
    }

    final json = jsonDecode(response.body);

    return (json["data"] as List)
        .map((e) => UserMeal.fromJson(e))
        .toList();
  }

  //----------------------------------------------------------
  // Meal History
  //----------------------------------------------------------

  Future<List<UserMeal>> getMealHistory() async {
    final response = await http.get(
      Uri.parse("$baseUrl/UserMeal/history"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load meal history");
    }

    final json = jsonDecode(response.body);

    return (json["data"] as List)
        .map((e) => UserMeal.fromJson(e))
        .toList();
  }

  //----------------------------------------------------------
  // Nutrition Summary
  //----------------------------------------------------------

Future<NutritionSummary> getNutritionSummary() async {
  final headers = await _headers();

  print("========== NUTRITION SUMMARY ==========");
  print("URL: $baseUrl/UserMeal/summary");
  print("Headers: $headers");

  final response = await http.get(
    Uri.parse("$baseUrl/UserMeal/summary"),
    headers: headers,
  );

  print("Status Code: ${response.statusCode}");
  print("Response Body: ${response.body}");

  if (response.statusCode == 200) {
    final json = jsonDecode(response.body);

    return NutritionSummary.fromJson(json["data"]);
  }

  throw Exception(
    "Nutrition API Error (${response.statusCode}): ${response.body}",
  );
}

  //----------------------------------------------------------
  // Delete Logged Meal
  //----------------------------------------------------------

  Future<void> deleteMeal(String id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/UserMeal/$id"),
      headers: await _headers(),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to delete meal");
    }
  }
}