import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/notification/notification_model.dart';
import '../core//constants/api_constants.dart';
import '../utils/token_manager.dart';

class NotificationService {
  //----------------------------------------------------------
  // Headers
  //----------------------------------------------------------

  Future<Map<String, String>> _headers() async {
    final token = await TokenManager.getToken();

    return {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };
  }

  //----------------------------------------------------------
  // GET ALL NOTIFICATIONS
  //----------------------------------------------------------

  Future<List<NotificationModel>> getNotifications() async {
    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/Notification"),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      final List data = json["data"];

      return data
          .map((e) => NotificationModel.fromJson(e))
          .toList();
    }

    throw Exception("Failed to load notifications");
  }

  //----------------------------------------------------------
  // GET UNREAD NOTIFICATIONS
  //----------------------------------------------------------

  Future<List<NotificationModel>> getUnreadNotifications() async {
    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/Notification/unread"),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      final List data = json["data"];

      return data
          .map((e) => NotificationModel.fromJson(e))
          .toList();
    }

    throw Exception("Failed to load unread notifications");
  }

  //----------------------------------------------------------
  // GET UNREAD COUNT
  //----------------------------------------------------------

  Future<int> getUnreadCount() async {
    final response = await http.get(
      Uri.parse("${ApiConstants.baseUrl}/Notification/count"),
      headers: await _headers(),
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      return json["data"]["unreadCount"] ?? 0;
    }

    throw Exception("Failed to load notification count");
  }

  //----------------------------------------------------------
  // MARK AS READ
  //----------------------------------------------------------

  Future<bool> markAsRead(String notificationId) async {
    final response = await http.put(
      Uri.parse(
        "${ApiConstants.baseUrl}/Notification/$notificationId/read",
      ),
      headers: await _headers(),
    );

    return response.statusCode == 200;
  }

  //----------------------------------------------------------
  // MARK ALL AS READ
  //----------------------------------------------------------

  Future<bool> markAllAsRead() async {
    final response = await http.put(
      Uri.parse(
        "${ApiConstants.baseUrl}/Notification/read-all",
      ),
      headers: await _headers(),
    );

    return response.statusCode == 200;
  }

  //----------------------------------------------------------
  // DELETE NOTIFICATION
  //----------------------------------------------------------

  Future<bool> deleteNotification(String notificationId) async {
    final response = await http.delete(
      Uri.parse(
        "${ApiConstants.baseUrl}/Notification/$notificationId",
      ),
      headers: await _headers(),
    );

    return response.statusCode == 200;
  }
}