import 'package:flutter/material.dart';

import '../../models/streak/streak_dashboard_response.dart';
import '../../services/api_service.dart';

class StreakScreen extends StatefulWidget {
  const StreakScreen({super.key});

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen> {
  //----------------------------------------------------------
  // API
  //----------------------------------------------------------

  final ApiService _api = ApiService();

  //----------------------------------------------------------
  // Variables
  //----------------------------------------------------------

  StreakDashboardResponse? dashboard;

  bool isLoading = true;

  bool hasError = false;

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadDashboard();
  }

  //----------------------------------------------------------
  // Load Dashboard
  //----------------------------------------------------------

  Future<void> loadDashboard() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      dashboard = await _api.getStreakDashboard();

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  //----------------------------------------------------------
  // Build
  //----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6F7FB),

      appBar: AppBar(
        title: const Text(
          "Streaks",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: Builder(
          builder: (context) {
            if (isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (hasError) {
              return ListView(
                children: const [
                  SizedBox(height: 250),

                  Center(
                    child: Text(
                      "Failed to load streaks",
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),

              children: [
                //--------------------------------------------------
                // Header
                //--------------------------------------------------

                const Text(
                  "Keep your streak alive 🔥",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Best Streak : ${dashboard?.bestStreak ?? 0} Days",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade700,
                  ),
                ),

                const SizedBox(height: 24),
                //--------------------------------------------------
                // Summary Cards
                //--------------------------------------------------

                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: "Best Streak",
                        value: "${dashboard?.bestStreak ?? 0}",
                        subtitle: "Days",
                        icon: Icons.emoji_events,
                        color: Colors.orange,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _SummaryCard(
                        title: "Active",
                        value: "${dashboard?.totalActiveStreaks ?? 0}",
                        subtitle: "Streaks",
                        icon: Icons.local_fire_department,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                //--------------------------------------------------
                // Workout
                //--------------------------------------------------

                _StreakCard(
                  title: "Workout Streak",
                  icon: Icons.fitness_center,
                  color: Colors.green,
                  current: dashboard?.currentWorkoutStreak ?? 0,
                  longest: dashboard?.longestWorkoutStreak ?? 0,
                ),

                const SizedBox(height: 16),

                //--------------------------------------------------
                // Water
                //--------------------------------------------------

                _StreakCard(
                  title: "Water Streak",
                  icon: Icons.water_drop,
                  color: Colors.blue,
                  current: dashboard?.currentWaterStreak ?? 0,
                  longest: dashboard?.longestWaterStreak ?? 0,
                ),

                const SizedBox(height: 16),

                //--------------------------------------------------
                // Weight Streak
                //--------------------------------------------------

                _StreakCard(
                  title: "Weight Logging",
                  icon: Icons.monitor_weight,
                  color: Colors.purple,
                  current: dashboard?.currentWeightStreak ?? 0,
                  longest: dashboard?.longestWeightStreak ?? 0,
                ),

                const SizedBox(height: 16),

                //--------------------------------------------------
                // Step Streak
                //--------------------------------------------------

                _StreakCard(
                  title: "Step Streak",
                  icon: Icons.directions_walk,
                  color: Colors.teal,
                  current: dashboard?.currentStepStreak ?? 0,
                  longest: dashboard?.longestStepStreak ?? 0,
                ),

                const SizedBox(height: 24),

                //--------------------------------------------------
                // Today's Status
                //--------------------------------------------------

                const Text(
                  "Today's Progress",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                _StatusTile(
                  title: "Workout",
                  completed: dashboard?.workoutCompletedToday ?? false,
                  icon: Icons.fitness_center,
                ),

                _StatusTile(
                  title: "Water Goal",
                  completed: dashboard?.waterCompletedToday ?? false,
                  icon: Icons.water_drop,
                ),

                _StatusTile(
                  title: "Weight Logged",
                  completed: dashboard?.weightLoggedToday ?? false,
                  icon: Icons.monitor_weight,
                ),

                _StatusTile(
                  title: "Step Goal",
                  completed: dashboard?.stepGoalCompletedToday ?? false,
                  icon: Icons.directions_walk,
                ),

                const SizedBox(height: 30),
              ],
            );
          },
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// Summary Card
////////////////////////////////////////////////////////////

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: color.withOpacity(.12),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            subtitle,
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// Streak Card
////////////////////////////////////////////////////////////

class _StreakCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final int current;
  final int longest;

  const _StreakCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.current,
    required this.longest,
  });

  @override
  Widget build(BuildContext context) {
    final progress = longest == 0 ? 0.0 : current / longest;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(.12),
                child: Icon(
                  icon,
                  color: color,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  "$current 🔥",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text(
                      "$current",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text("Current"),
                  ],
                ),
              ),

              Expanded(
                child: Column(
                  children: [
                    Text(
                      "$longest",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text("Longest"),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation(
                color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// Status Tile
////////////////////////////////////////////////////////////

class _StatusTile extends StatelessWidget {
  final String title;
  final bool completed;
  final IconData icon;

  const _StatusTile({
    required this.title,
    required this.completed,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: .5,
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              completed ? Colors.green.shade100 : Colors.red.shade100,
          child: Icon(
            icon,
            color: completed ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: Icon(
          completed ? Icons.check_circle : Icons.cancel,
          color: completed ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}