import 'dart:convert';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../core/constants/api_constants.dart';
import '../utils/token_manager.dart';

class FirebaseNotificationService {
  FirebaseNotificationService._();

  static final FirebaseNotificationService instance =
      FirebaseNotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();
  //----------------------------------------------------------
  // Initialize Firebase Notifications
  //----------------------------------------------------------
Future<void> _initializeLocalNotifications() async {
  const android = AndroidInitializationSettings('@mipmap/ic_launcher');

  const settings = InitializationSettings(
    android: android,
  );

  await _localNotifications.initialize(settings);

  const AndroidNotificationChannel channel =
      AndroidNotificationChannel(
    'fitness_channel',
    'Fitness Notifications',
    description: 'Fitness App Notifications',
    importance: Importance.max,
  );

  await _localNotifications
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

  Future<void> initialize() async {
    //----------------------------------------------------------
    // Request Permission
    //----------------------------------------------------------
await _initializeLocalNotifications();

    NotificationSettings settings =
        await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    debugPrint(
        "Notification Permission: ${settings.authorizationStatus}");

    //----------------------------------------------------------
    // Get Device Token
    //----------------------------------------------------------

    String? token = await _messaging.getToken();
print("FCM TOKEN: $token");
    debugPrint("FCM TOKEN:");
    debugPrint(token);

    if (token != null) {
      await saveToken(token);
    }

    //----------------------------------------------------------
    // Token Refresh
    //----------------------------------------------------------

    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint("FCM Token Refreshed");
      debugPrint(newToken);

      await saveToken(newToken);
    });

    //----------------------------------------------------------
    // Foreground Notification
    //----------------------------------------------------------

    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
  debugPrint("Foreground Notification");

  if (message.notification != null) {
    await _localNotifications.show(
      message.hashCode,
      message.notification!.title,
      message.notification!.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'fitness_channel',
          'Fitness Notifications',
          channelDescription: 'Fitness App Notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
});

    //----------------------------------------------------------
    // Notification Click
    //----------------------------------------------------------

    FirebaseMessaging.onMessageOpenedApp.listen(
      (RemoteMessage message) {
        debugPrint("Notification Clicked");

        debugPrint(message.data.toString());

        // TODO:
        // Navigate based on notification type
      },
    );

    //----------------------------------------------------------
    // App Opened From Notification
    //----------------------------------------------------------

    RemoteMessage? initialMessage =
        await FirebaseMessaging.instance.getInitialMessage();

    if (initialMessage != null) {
      debugPrint("Opened From Terminated State");

      debugPrint(initialMessage.data.toString());

      // TODO:
      // Navigate
    }
  }

  //----------------------------------------------------------
  // Save Token to Backend
  //----------------------------------------------------------

  Future<void> saveToken(String token) async {
    try {
      final jwt = await TokenManager.getToken();

      if (jwt == null) return;

      await http.post(
        Uri.parse("${ApiConstants.baseUrl}/Notification/device-token"),
        headers: {
          "Authorization": "Bearer $jwt",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "token": token,
        }),
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  //----------------------------------------------------------
  // Delete Token
  //----------------------------------------------------------

  Future<void> deleteToken() async {
    await _messaging.deleteToken();
  }

  //----------------------------------------------------------
  // Get Current Token
  //----------------------------------------------------------

  Future<String?> getToken() async {
    return await _messaging.getToken();
  }
}