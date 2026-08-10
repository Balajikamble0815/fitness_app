import 'package:fitness_app/models/stepscounter/step_dashboard_response.dart';
import 'package:fitness_app/services/health_service.dart';
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import 'step_history_screen.dart';

class StepScreen extends StatefulWidget {
  const StepScreen({super.key});

  @override
  State<StepScreen> createState() => _StepScreenState();
}

class _StepScreenState extends State<StepScreen> {
  final ApiService _api = ApiService();

  StepDashboardResponse? dashboard;
  final HealthService healthService = HealthService();

  bool isLoading = true;

  bool syncing = false;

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
    });

    dashboard = await _api.getStepDashboard();

    setState(() {
      isLoading = false;
    });
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refresh() async {
    await loadDashboard();
  }

  //----------------------------------------------------------
  // Sync Steps
  //----------------------------------------------------------

  Future<void> syncSteps() async {
    setState(() {
      syncing = true;
    });

    // We'll connect the phone sensor later.

    final data = await healthService.readTodayData();

    if (data != null) {
      await _api.syncSteps(
        stepCount: data.steps,
        distanceKm: data.distanceKm,
        caloriesBurned: data.calories,
      );
    }

    await loadDashboard();

    await loadDashboard();

    if (!mounted) return;

    setState(() {
      syncing = false;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Steps synchronized.")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Step Counter"), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : dashboard == null
          ? const Center(child: Text("No Data"))
          : RefreshIndicator(
              onRefresh: refresh,
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  //--------------------------------------------------
                  // Today's Steps
                  //--------------------------------------------------
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.directions_walk,
                            size: 70,
                            color: Colors.green,
                          ),

                          const SizedBox(height: 15),

                          const Text(
                            "Today's Steps",
                            style: TextStyle(color: Colors.grey, fontSize: 18),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            dashboard!.todaySteps.toString(),
                            style: const TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 20),

                          LinearProgressIndicator(
                            value: dashboard!.progress / 100,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(10),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            "${dashboard!.progress.toStringAsFixed(1)}% of ${dashboard!.goal} steps",
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  //--------------------------------------------------
                  // Statistics
                  //--------------------------------------------------
                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          title: "Distance",
                          value:
                              "${dashboard!.distanceKm.toStringAsFixed(2)} km",
                          icon: Icons.route,
                          color: Colors.blue,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _infoCard(
                          title: "Calories",
                          value:
                              "${dashboard!.caloriesBurned.toStringAsFixed(0)} kcal",
                          icon: Icons.local_fire_department,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          title: "Current Streak",
                          value: "${dashboard!.currentStepStreak} Days",
                          icon: Icons.local_fire_department,
                          color: Colors.red,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: _infoCard(
                          title: "Longest Streak",
                          value: "${dashboard!.longestStepStreak} Days",
                          icon: Icons.emoji_events,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  //--------------------------------------------------
                  // Averages
                  //--------------------------------------------------
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Statistics",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Divider(height: 25),

                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.calendar_view_week,
                              color: Colors.indigo,
                            ),
                            title: const Text("Weekly Average"),
                            trailing: Text(
                              dashboard!.weeklyAverageSteps.toStringAsFixed(0),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.calendar_month,
                              color: Colors.green,
                            ),
                            title: const Text("Monthly Average"),
                            trailing: Text(
                              dashboard!.monthlyAverageSteps.toStringAsFixed(0),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.trending_up,
                              color: Colors.deepPurple,
                            ),
                            title: const Text("Highest Steps"),
                            trailing: Text(
                              dashboard!.highestSteps.toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  //--------------------------------------------------
                  // Sync Button
                  //--------------------------------------------------
                  SizedBox(
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: syncing ? null : syncSteps,
                      icon: syncing
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.sync),
                      label: Text(
                        syncing ? "Syncing..." : "Sync Steps",
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  //--------------------------------------------------
                  // History Button
                  //--------------------------------------------------
                  SizedBox(
                    height: 55,
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.history),
                      label: const Text(
                        "View Step History",
                        style: TextStyle(fontSize: 16),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StepHistoryScreen(),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

                  //--------------------------------------------------
                  // Sensor Status
                  //--------------------------------------------------
                  Card(
                    color: Colors.green.shade50,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.sensors, color: Colors.green),
                      title: const Text(
                        "Step Sensor",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text(
                        "Ready for automatic step synchronization.",
                      ),
                      trailing: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
  //----------------------------------------------------------
  // Information Card
  //----------------------------------------------------------

  Widget _infoCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 30),
            ),

            const SizedBox(height: 15),

            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
