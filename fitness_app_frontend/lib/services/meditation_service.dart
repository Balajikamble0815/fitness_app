import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_constants.dart';
import '../models/meditation/meditation.dart';
import '../models/meditation/meditation_history.dart';
import '../models/meditation/meditation_stats.dart';

class MeditationService {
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
  // START MEDITATION
  //----------------------------------------------------------

  Future<Meditation?> startMeditation({
    required int sessionType,
    String? customTitle,
    required int durationMinutes,
    bool isBreathingExercise = false,
    String? notes,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/Meditation/start"),
        headers: await _headers(),
        body: jsonEncode({
          "sessionType": sessionType,
          "customTitle": customTitle,
          "durationMinutes": durationMinutes,
          "isBreathingExercise": isBreathingExercise,
          "notes": notes,
        }),
      );

      print("========== START MEDITATION ==========");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return Meditation.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  //----------------------------------------------------------
  // FINISH MEDITATION
  //----------------------------------------------------------

  Future<Meditation?> finishMeditation({
    required String sessionId,
    required int durationMinutes,
    required int caloriesBurned,
    bool isCompleted = true,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/Meditation/finish"),
        headers: await _headers(),
        body: jsonEncode({
          "sessionId": sessionId,
          "durationMinutes": durationMinutes,
          "caloriesBurned": caloriesBurned,
          "isCompleted": isCompleted,
        }),
      );

      print("========== FINISH MEDITATION ==========");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return Meditation.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  //----------------------------------------------------------
  // GET TODAY MEDITATION
  //----------------------------------------------------------

  Future<Meditation?> getTodayMeditation() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/Meditation/today"),
        headers: await _headers(),
      );

      print("========== TODAY MEDITATION ==========");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return Meditation.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  //----------------------------------------------------------
  // HISTORY
  //----------------------------------------------------------

  Future<List<MeditationHistory>> getHistory() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/Meditation/history"),
        headers: await _headers(),
      );

      print("========== MEDITATION HISTORY ==========");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return (json["data"] as List)
            .map((e) => MeditationHistory.fromJson(e))
            .toList();
      }

      return [];
    } catch (e) {
      print(e);
      return [];
    }
  }

  //----------------------------------------------------------
  // STATISTICS
  //----------------------------------------------------------

  Future<MeditationStats?> getStatistics() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/Meditation/stats"),
        headers: await _headers(),
      );

      print("========== MEDITATION STATS ==========");
      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);

        return MeditationStats.fromJson(json["data"]);
      }

      return null;
    } catch (e) {
      print(e);
      return null;
    }
  }

  //----------------------------------------------------------
  // DELETE SESSION
  //----------------------------------------------------------

  Future<bool> deleteMeditation(String sessionId) async {
    try {
      final response = await http.delete(
        Uri.parse("$baseUrl/Meditation/$sessionId"),
        headers: await _headers(),
      );

      print("========== DELETE MEDITATION ==========");
      print(response.statusCode);
      print(response.body);

      return response.statusCode == 200;
    } catch (e) {
      print(e);
      return false;
    }
  }
}