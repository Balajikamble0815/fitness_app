import 'dart:convert';

import 'package:fitness_app/models/dailygoal/daily_goal.dart';
import 'package:fitness_app/models/dailygoal/daily_goal_progress.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_constants.dart';


class DailyGoalService {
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
  // GET DAILY GOAL
  //----------------------------------------------------------

  Future<DailyGoal?> getDailyGoal() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/DailyGoal"),
        headers: await _headers(),
      );

      print("========== GET DAILY GOAL ==========");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return DailyGoal.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  //----------------------------------------------------------
  // CREATE DAILY GOAL
  //----------------------------------------------------------

  Future<bool> createGoal({
    required int caloriesGoal,
    required int stepsGoal,
    required int waterGoal,
    required int workoutMinutesGoal,
    required double proteinGoal,
    required double carbsGoal,
    required double fatGoal,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/DailyGoal"),
        headers: await _headers(),
        body: jsonEncode({
          "caloriesGoal": caloriesGoal,
          "stepsGoal": stepsGoal,
          "waterGoal": waterGoal,
          "workoutMinutesGoal": workoutMinutesGoal,
          "proteinGoal": proteinGoal,
          "carbsGoal": carbsGoal,
          "fatGoal": fatGoal,
        }),
      );

      print("========== CREATE DAILY GOAL ==========");
      print(response.statusCode);
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }

  //----------------------------------------------------------
  // UPDATE DAILY GOAL
  //----------------------------------------------------------

  Future<bool> updateGoal({
    required int caloriesGoal,
    required int stepsGoal,
    required int waterGoal,
    required int workoutMinutesGoal,
    required double proteinGoal,
    required double carbsGoal,
    required double fatGoal,
  }) async {
    try {
      final response = await http.put(
        Uri.parse("$baseUrl/DailyGoal"),
        headers: await _headers(),
        body: jsonEncode({
          "caloriesGoal": caloriesGoal,
          "stepsGoal": stepsGoal,
          "waterGoal": waterGoal,
          "workoutMinutesGoal": workoutMinutesGoal,
          "proteinGoal": proteinGoal,
          "carbsGoal": carbsGoal,
          "fatGoal": fatGoal,
        }),
      );

      print("========== UPDATE DAILY GOAL ==========");
      print(response.statusCode);
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }

  //----------------------------------------------------------
  // DAILY GOAL PROGRESS
  //----------------------------------------------------------

  Future<DailyGoalProgress?> getProgress() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/DailyGoal/progress"),
        headers: await _headers(),
      );

      print("========== DAILY GOAL PROGRESS ==========");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return DailyGoalProgress.fromJson(
          json["data"],
        );
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  //----------------------------------------------------------
  // DELETE DAILY GOAL
  //----------------------------------------------------------

  Future<bool> deleteGoal() async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/DailyGoal"),
        headers: await _headers(),
      );

      print("========== DELETE DAILY GOAL ==========");
      print(response.statusCode);
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }
}