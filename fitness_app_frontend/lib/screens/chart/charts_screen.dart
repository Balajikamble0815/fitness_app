import 'package:flutter/material.dart';

import '../../models/charts_dashboard_response.dart';
import '../../services/api_service.dart';

import 'weight_chart.dart';
import 'water_chart.dart';
import 'workout_chart.dart';
import 'calories_chart.dart';

class ChartsScreen extends StatefulWidget {
  const ChartsScreen({super.key});

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  final ApiService _api = ApiService();

  ChartsDashboardResponse? dashboard;

  bool isLoading = true;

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

    dashboard = await _api.getChartsDashboard();

    setState(() {
      isLoading = false;
    });
  }

  Future<void> refresh() async {
    await loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness Analytics"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : dashboard == null
              ? const Center(
                  child: Text("No Data"),
                )
              : RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      //--------------------------------------------------
                      // Dashboard Cards
                      //--------------------------------------------------

                      Row(
                        children: [
                          Expanded(
                            child: _buildCard(
                              "Weight",
                              "${dashboard!.currentWeight.toStringAsFixed(1)} kg",
                              Icons.monitor_weight,
                              Colors.deepPurple,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: _buildCard(
                              "BMI",
                              dashboard!.currentBMI.toStringAsFixed(1),
                              Icons.favorite,
                              Colors.red,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _buildCard(
                              "Workout Days",
                              dashboard!.workoutDays.toString(),
                              Icons.fitness_center,
                              Colors.blue,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: _buildCard(
                              "Calories",
                              dashboard!.totalCalories.toString(),
                              Icons.local_fire_department,
                              Colors.orange,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      _buildCard(
                        "Water Intake",
                        "${dashboard!.totalWater} ml",
                        Icons.water_drop,
                        Colors.cyan,
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        "Charts",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      //--------------------------------------------------
                      // Weight Chart
                      //--------------------------------------------------

                      _buildNavigationCard(
                        title: "Weight Progress",
                        subtitle: "Track your weight trend",
                        icon: Icons.monitor_weight,
                        color: Colors.deepPurple,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const WeightChart(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      //--------------------------------------------------
                      // Water Chart
                      //--------------------------------------------------

                      _buildNavigationCard(
                        title: "Water Intake",
                        subtitle: "Daily hydration statistics",
                        icon: Icons.water_drop,
                        color: Colors.cyan,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const WaterChart(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      //--------------------------------------------------
                      // Workout Chart
                      //--------------------------------------------------

                      _buildNavigationCard(
                        title: "Workout Activity",
                        subtitle:
                            "Completed workouts history",
                        icon: Icons.fitness_center,
                        color: Colors.blue,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const WorkoutChart(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 12),

                      //--------------------------------------------------
                      // Calories Chart
                      //--------------------------------------------------

                      _buildNavigationCard(
                        title: "Calories Burned",
                        subtitle:
                            "Calories burned over time",
                        icon: Icons.local_fire_department,
                        color: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const CaloriesChart(),
                            ),
                          );
                        },
                      ),

                      const SizedBox(height: 25),
                    ],
                  ),
                ),
    );
  }

  //----------------------------------------------------------
  // Dashboard Card
  //----------------------------------------------------------
  Widget _buildCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 36,
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //----------------------------------------------------------
  // Navigation Card
  //----------------------------------------------------------
  Widget _buildNavigationCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withOpacity(0.15),
          child: Icon(
            icon,
            color: color,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios),
      ),
    );
  }
}