import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/meal_provider.dart';
import 'screens/splash/splash_screen.dart';
import 'services/firebase_background_handler.dart';
import 'services/firebase_notification_service.dart';

class MyHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback =
          (X509Certificate cert, String host, int port) {
        return true;
      };
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  HttpOverrides.global = MyHttpOverrides();

  //----------------------------------------------------------
  // Firebase Initialization
  //----------------------------------------------------------

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  //----------------------------------------------------------
  // Background Notifications
  //----------------------------------------------------------

  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  //----------------------------------------------------------
  // Initialize Firebase Notifications
  //----------------------------------------------------------

  await FirebaseNotificationService.instance.initialize();

  runApp(const FitnessApp());
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [

        //------------------------------------------------------
        // Meal Provider
        //------------------------------------------------------

        ChangeNotifierProvider(
          create: (_) => MealProvider(),
        ),

      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: "Fitness App",
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}