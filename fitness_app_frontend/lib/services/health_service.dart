import 'dart:io';

import 'package:health/health.dart';

class StepData {
  final int steps;
  final double distanceKm;
  final double calories;

  StepData({
    required this.steps,
    required this.distanceKm,
    required this.calories,
  });
}

class HealthService {
  final Health health = Health();

  //----------------------------------------------------------
  // Initialize
  //----------------------------------------------------------

  Future<bool> initialize() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      return false;
    }

    return true;
  }

  //----------------------------------------------------------
  // Request Permissions
  //----------------------------------------------------------

  Future<bool> requestPermissions() async {
    final types = [
      HealthDataType.STEPS,
    ];

    final permissions = [
      HealthDataAccess.READ,
    ];

    bool granted = await health.requestAuthorization(
      types,
      permissions: permissions,
    );

    return granted;
  }

  //----------------------------------------------------------
  // Read Today's Steps
  //----------------------------------------------------------

Future<StepData> getTodaySteps() async {
  final now = DateTime.now();

  final start = DateTime(
    now.year,
    now.month,
    now.day,
  );

  print("========== STEP DEBUG ==========");
  print("Start : $start");
  print("End   : $now");

  int steps = 0;

  try {
    final result = await health.getTotalStepsInInterval(
      start,
      now,
    );

    print("Raw Step Result : $result");

    steps = result ?? 0;

    print("Today's Steps : $steps");
  } catch (e, stack) {
    print("STEP ERROR");
    print(e);
    print(stack);
    steps = 0;
  }

  double distanceKm = steps * 0.000762;

  double calories = steps * 0.04;

  return StepData(
    steps: steps,
    distanceKm: distanceKm,
    calories: calories,
  );
}
    //----------------------------------------------------------
  // Check Health Connect Availability
  //----------------------------------------------------------

  Future<bool> isAvailable() async {
    try {
      return await health.isHealthConnectAvailable();
    } catch (_) {
      return false;
    }
  }

  //----------------------------------------------------------
  // Check Permission Status
  //----------------------------------------------------------

  Future<bool> hasPermissions() async {
    try {
      return await health.hasPermissions(
            [HealthDataType.STEPS],
            permissions: [HealthDataAccess.READ],
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  //----------------------------------------------------------
  // Re-request Permissions
  //----------------------------------------------------------

  Future<bool> ensurePermissions() async {
    final granted = await hasPermissions();

    if (granted) {
      return true;
    }

    return await requestPermissions();
  }

  //----------------------------------------------------------
  // Revoke Permissions (Optional)
  //----------------------------------------------------------

  Future<void> revokePermissions() async {
    try {
      await health.revokePermissions();
    } catch (_) {}
  }

  //----------------------------------------------------------
  // Read Only Step Count
  //----------------------------------------------------------

  Future<int> getStepCount() async {
    final data = await getTodaySteps();
    return data.steps;
  }

  //----------------------------------------------------------
  // Read Only Distance
  //----------------------------------------------------------

  Future<double> getDistance() async {
    final data = await getTodaySteps();
    return data.distanceKm;
  }

  //----------------------------------------------------------
  // Read Only Calories
  //----------------------------------------------------------

  Future<double> getCalories() async {
    final data = await getTodaySteps();
    return data.calories;
  }

  //----------------------------------------------------------
  // Sync Data Helper
  //----------------------------------------------------------

Future<StepData?> readTodayData() async {
  print("========== HEALTH CHECK ==========");

  final available = await isAvailable();
  print("Available : $available");

  if (!available) {
    return null;
  }

  final permission = await ensurePermissions();
  print("Permission : $permission");

  if (!permission) {
    return null;
  }

  final data = await getTodaySteps();

  print("Steps : ${data.steps}");

  return data;
}
}

