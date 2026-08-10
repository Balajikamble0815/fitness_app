import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  debugPrint("Background Notification");

  debugPrint(message.notification?.title);
  debugPrint(message.notification?.body);

  debugPrint(message.data.toString());
}