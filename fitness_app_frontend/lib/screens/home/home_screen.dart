import 'package:fitness_app/screens/chart/charts_screen.dart';
import 'package:fitness_app/screens/dailygoal/daily_goal_screen.dart';
import 'package:fitness_app/screens/meal/meal_screen.dart';
import 'package:fitness_app/screens/progress/progress_screen.dart';
import 'package:flutter/material.dart';

import '../../models/dashboard_response.dart';
import '../../services/api_service.dart';
import '../../widgets/dashboard_card.dart';
import '../profile/profile_screen.dart';
import '../workout/workout_screen.dart';
import '../workout/workout_history_screen.dart';
import '../water/water_screen.dart';
import '../weight/weight_screen.dart';
import '../stepscounter/step_screen.dart';
import '../streak/streak_screen.dart';
import '../../screens/notifications/notification_screen.dart';
import '../../services/notification_service.dart';
//-------------------------------------------------------
// Greeting Helper
//-------------------------------------------------------

String getGreeting() {
  final hour = DateTime.now().hour;

  if (hour >= 5 && hour < 12) {
    return "🌅 Good Morning";
  } else if (hour >= 12 && hour < 17) {
    return "☀️ Good Afternoon";
  } else if (hour >= 17 && hour < 21) {
    return "🌇 Good Evening";
  } else {
    return "🌙 Good Night";
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color background = Color(0xFFF5F6FA);

  int currentIndex = 0;

  final ApiService apiService = ApiService();
  final NotificationService _notificationService = NotificationService();

  int unreadNotificationCount = 0;
  DashboardResponse? dashboard;

  bool isLoading = true;
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    loadDashboard();
    loadNotificationCount();
  }
Future<void> refreshDashboard() async {
  await loadDashboard();
  await loadNotificationCount();
}
  Future<void> loadNotificationCount() async {
    try {
      unreadNotificationCount = await _notificationService.getUnreadCount();

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }
  //-------------------------------------------------------
  // Load Dashboard
  //-------------------------------------------------------

 Future<void> loadDashboard() async {
  print("STEP 1");

  setState(() {
    isLoading = true;
    hasError = false;
  });

  try {
    print("STEP 2");

    final data = await apiService.getDashboard();

    print("STEP 3");

    setState(() {
      dashboard = data;
      isLoading = false;
    });

    print("STEP 4");
  } catch (e, stack) {
    print("ERROR: $e");
    print(stack);

    setState(() {
      hasError = true;
      isLoading = false;
    });
  }
}
Future<void> _openNotifications() async {
  await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const NotificationScreen(),
    ),
  );

  loadNotificationCount();
}
  //-------------------------------------------------------
  // Navigation
  //-------------------------------------------------------

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }
void _openMealScreen() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const MealScreen(),
    ),
  );
}
  void _openChartsScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChartsScreen()),
    );
  }

  void _openStepScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StepScreen()),
    );
  }

  void _openWorkouts() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WorkoutScreen()),
    );
  }

  void _openWorkoutHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WorkoutHistoryScreen()),
    );
  }

  void _openProgressScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProgressScreen()),
    );
  }

  void _openStreakScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const StreakScreen()),
    );
  }
void _openDailyGoalScreen() {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => const DailyGoalScreen(),
    ),
  );
}
  void _openWeightScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WeightScreen()),
    );
  }

  void _openWaterScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WaterScreen()),
    );
  }

  void _onNavTap(int index) {
    switch (index) {
      case 0:
        setState(() => currentIndex = index);
        break;

      case 1:
        _openWorkouts();
        break;

      case 2:
        _openProgressScreen();
        break;

      case 3:
        _openChartsScreen();
        break;
 case 4:
      _openMealScreen();
      break;
      case 5:
        _openProfile();
        break;
    }
  }

  //-------------------------------------------------------
  // Build
  //-------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: Colors.black87,
        title: const Text(
          "Fitness Tracker",
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [

  //------------------------------------
  // Notification Bell
  //------------------------------------

  Stack(
    children: [

      IconButton(
        onPressed: _openNotifications,
        icon: const Icon(Icons.notifications_outlined),
      ),

      if (unreadNotificationCount > 0)
        Positioned(
          right: 8,
          top: 8,
          child: Container(
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(
              minHeight: 18,
              minWidth: 18,
            ),
            decoration: const BoxDecoration(
              color: Colors.red,
              shape: BoxShape.circle,
            ),
            child: Text(
              unreadNotificationCount > 99
                  ? "99+"
                  : unreadNotificationCount.toString(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
    ],
  ),

  //------------------------------------
  // Profile
  //------------------------------------

  Padding(
    padding: const EdgeInsets.only(right: 16),
    child: GestureDetector(
      onTap: _openProfile,
      child: const CircleAvatar(
        backgroundColor: Color(0xFFEDEFF7),
        child: Icon(
          Icons.person,
          color: Colors.black54,
        ),
      ),
    ),
  ),
],
      ),
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: _onNavTap,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: "Workout",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: "Progress",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: "Charts"),
            BottomNavigationBarItem(
    icon: Icon(Icons.restaurant_menu),
    label: "Meals",
  ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (hasError) {
      return _buildErrorState();
    }

    return RefreshIndicator(
      onRefresh: refreshDashboard,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              getGreeting(),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dashboard?.fullName ?? "",
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 24),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.90,
              children: [
                DashboardCard(
                  title: "BMI",
                  value: _formatBmi(dashboard?.bmi),
                  icon: Icons.favorite,
                  color: Colors.red,
                ),
                GestureDetector(
                  onTap: _openWaterScreen,
                  child: DashboardCard(
                    title: "Water",
                    value: "${dashboard?.waterToday ?? 0} L",
                    icon: Icons.water_drop,
                    color: Colors.blue,
                  ),
                ),
                DashboardCard(
                  title: "Workout",
                  value: "${dashboard?.workoutDays ?? 0}",
                  icon: Icons.fitness_center,
                  color: Colors.green,
                ),
                GestureDetector(
                  onTap: _openWeightScreen,
                  child: DashboardCard(
                    title: "Weight",
                    value: "${dashboard?.weight ?? 0} kg",
                    icon: Icons.monitor_weight,
                    color: Colors.purple,
                  ),
                ),
                GestureDetector(
                  onTap: _openStepScreen,
                  child: DashboardCard(
                    title: "Steps",
                    value: "${dashboard?.todaySteps ?? 0}",
                    icon: Icons.directions_walk,
                    color: Colors.teal,
                  ),
                ),
                GestureDetector(
                  onTap: _openStreakScreen,
                  child: DashboardCard(
                    title: "Streaks",
                    value: "🔥",
                    icon: Icons.local_fire_department,
                    color: Colors.orange,
                  ),
                ),
                GestureDetector(
  onTap: _openDailyGoalScreen,
  child: DashboardCard(
    title: "Daily Goal",
    value: "🎯",
    icon: Icons.flag,
    color: Colors.indigo,
  ),
),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              "Today's Workout",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 12),
            _TodaysWorkoutCard(onStart: _openWorkouts),
            const SizedBox(height: 20),
            const Text(
              "Body Stats",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 12),
            _StatsCard(dashboard: dashboard, formatBmi: _formatBmi),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 56, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text(
              "Couldn't load your dashboard",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              "Check your connection and try again.",
              style: TextStyle(color: Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: loadDashboard,
              icon: const Icon(Icons.refresh),
              label: const Text("Retry"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatBmi(double? bmi) {
    if (bmi == null) return "0.0";
    return bmi.toStringAsFixed(1);
  }
}

//-------------------------------------------------------
// Today's Workout Card
//-------------------------------------------------------

class _TodaysWorkoutCard extends StatelessWidget {
  const _TodaysWorkoutCard({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Row(
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.fitness_center,
              size: 32,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Chest Workout",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                SizedBox(height: 4),
                Text("30 Minutes", style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onStart,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text("Start"),
          ),
        ],
      ),
    );
  }
}

//-------------------------------------------------------
// Stats Card
//-------------------------------------------------------

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.dashboard, required this.formatBmi});

  final DashboardResponse? dashboard;
  final String Function(double?) formatBmi;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Column(
        children: [
          _StatRow(
            icon: Icons.height,
            label: "Height",
            value: "${dashboard?.height ?? 0} cm",
          ),
          const Divider(height: 1),
          _StatRow(
            icon: Icons.monitor_weight,
            label: "Weight",
            value: "${dashboard?.weight ?? 0} kg",
          ),
          const Divider(height: 1),
          _StatRow(
            icon: Icons.favorite,
            label: "BMI",
            value: formatBmi(dashboard?.bmi),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.black54),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

//-------------------------------------------------------
// Shared Soft Card
//-------------------------------------------------------

class _SoftCard extends StatelessWidget {
  const _SoftCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}
