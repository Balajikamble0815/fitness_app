import 'package:flutter/material.dart';

import '../../models/workout_history.dart';
import '../../services/api_service.dart';
import 'workout_details_screen.dart';

class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  State<WorkoutHistoryScreen> createState() =>
      _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState
    extends State<WorkoutHistoryScreen> {
  //--------------------------------------------------
  // API
  //--------------------------------------------------

  final ApiService apiService = ApiService();

  //--------------------------------------------------
  // Variables
  //--------------------------------------------------

  List<WorkoutHistory> workouts = [];

  bool isLoading = true;

  bool hasError = false;

  //--------------------------------------------------
  // Init
  //--------------------------------------------------

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  //--------------------------------------------------
  // Load Workout History
  //--------------------------------------------------

  Future<void> loadHistory() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final data = await apiService.getWorkoutHistory();

      setState(() {
        workouts = data;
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

  //--------------------------------------------------
  // Refresh
  //--------------------------------------------------

  Future<void> refreshData() async {
    await loadHistory();
  }

  //--------------------------------------------------
  // Build
  //--------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        title: const Text("Workout History"),
        centerTitle: true,
      ),

      body: _buildBody(),
    );
  }

  //--------------------------------------------------
  // Body
  //--------------------------------------------------

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (hasError) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: loadHistory,
          icon: const Icon(Icons.refresh),
          label: const Text("Retry"),
        ),
      );
    }

    if (workouts.isEmpty) {
      return const Center(
        child: Text(
          "No Workout History Found",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: workouts.length,
        itemBuilder: (context, index) {
          final workout = workouts[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkoutDetailsScreen(
                      workoutId: workout.id,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    //--------------------------------------------------
                    // Top Row
                    //--------------------------------------------------

                    Row(
                      children: [
                        Container(
                          height: 65,
                          width: 65,
                          decoration: BoxDecoration(
                            color: Colors.green.shade100,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.fitness_center,
                            size: 34,
                            color: Colors.green,
                          ),
                        ),

                        const SizedBox(width: 15),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                workout.workoutName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                workout.workoutCategory,
                                style: TextStyle(
                                  color: Colors.grey.shade600,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                formatDate(workout.workoutDate),
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        _statusChip(workout.status),
                      ],
                    ),

                    const SizedBox(height: 20),

                    //--------------------------------------------------
                    // Statistics
                    //--------------------------------------------------

                    Row(
                      children: [
                        Expanded(
                          child: _statItem(
                            Icons.timer,
                            "${workout.durationMinutes} Min",
                            "Duration",
                            Colors.orange,
                          ),
                        ),

                        Expanded(
                          child: _statItem(
                            Icons.local_fire_department,
                            "${workout.totalCaloriesBurned}",
                            "Calories",
                            Colors.red,
                          ),
                        ),

                        Expanded(
                          child: _statItem(
                            Icons.list_alt,
                            "${workout.totalExercises}",
                            "Exercises",
                            Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  //--------------------------------------------------
  // Status Chip
  //--------------------------------------------------

  Widget _statusChip(String status) {
    Color color;

    switch (status.toLowerCase()) {
      case "completed":
        color = Colors.green;
        break;

      case "started":
        color = Colors.orange;
        break;

      case "cancelled":
        color = Colors.red;
        break;

      default:
        color = Colors.blueGrey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  //--------------------------------------------------
  // Statistic Item
  //--------------------------------------------------

  Widget _statItem(
    IconData icon,
    String value,
    String title,
    Color color,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 28,
        ),

        const SizedBox(height: 8),

        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          title,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  //--------------------------------------------------
  // Date Formatter
  //--------------------------------------------------

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year} "
        "${date.hour.toString().padLeft(2, '0')}:"
        "${date.minute.toString().padLeft(2, '0')}";
  }
}