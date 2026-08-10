import 'package:flutter/material.dart';

import '../../models/workout_details.dart';
import '../../services/api_service.dart';

class WorkoutDetailsScreen extends StatefulWidget {
  final String workoutId;

  const WorkoutDetailsScreen({
    super.key,
    required this.workoutId,
  });

  @override
  State<WorkoutDetailsScreen> createState() =>
      _WorkoutDetailsScreenState();
}

class _WorkoutDetailsScreenState
    extends State<WorkoutDetailsScreen> {
  //--------------------------------------------------
  // API
  //--------------------------------------------------

  final ApiService apiService = ApiService();

  //--------------------------------------------------
  // Variables
  //--------------------------------------------------

  WorkoutDetails? workout;

  bool isLoading = true;

  bool hasError = false;

  //--------------------------------------------------
  // Init
  //--------------------------------------------------

  @override
  void initState() {
    super.initState();
    loadWorkout();
  }

  //--------------------------------------------------
  // Load Workout Details
  //--------------------------------------------------

  Future<void> loadWorkout() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final data =
          await apiService.getWorkoutDetails(widget.workoutId);

      setState(() {
        workout = data;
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
  // Build
  //--------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        title: const Text("Workout Details"),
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

    if (hasError || workout == null) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: loadWorkout,
          icon: const Icon(Icons.refresh),
          label: const Text("Retry"),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
                    //--------------------------------------------------
          // Workout Summary Card
          //--------------------------------------------------

          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout!.workoutName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    workout!.workoutCategory,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: _statusChip(workout!.status),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          //--------------------------------------------------
          // Workout Statistics
          //--------------------------------------------------

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            childAspectRatio: 1.2,
            children: [
              _statCard(
                Icons.timer,
                "Duration",
                "${workout!.durationMinutes} Min",
                Colors.orange,
              ),
              _statCard(
                Icons.local_fire_department,
                "Calories",
                "${workout!.totalCaloriesBurned}",
                Colors.red,
              ),
              _statCard(
                Icons.fitness_center,
                "Exercises",
                "${workout!.totalExercises}",
                Colors.green,
              ),
              _statCard(
                Icons.calendar_today,
                "Date",
                formatDate(workout!.workoutDate),
                Colors.blue,
              ),
            ],
          ),

          const SizedBox(height: 25),

          //--------------------------------------------------
          // Workout Timing
          //--------------------------------------------------

          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.play_circle_fill,
                      color: Colors.green,
                    ),
                    title: const Text("Start Time"),
                    trailing: Text(
                      formatTime(workout!.startTime),
                    ),
                  ),

                  const Divider(),

                  ListTile(
                    leading: const Icon(
                      Icons.stop_circle,
                      color: Colors.red,
                    ),
                    title: const Text("End Time"),
                    trailing: Text(
                      workout!.endTime == null
                          ? "-"
                          : formatTime(workout!.endTime!),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          //--------------------------------------------------
          // Notes
          //--------------------------------------------------

          if (workout!.notes != null &&
              workout!.notes!.trim().isNotEmpty)
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Workout Notes",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      workout!.notes!,
                      style: TextStyle(
                        color: Colors.grey.shade700,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 25),

          const Text(
            "Exercises Performed",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),
                    //--------------------------------------------------
          // Exercise List
          //--------------------------------------------------

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: workout!.exercises.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final exercise = workout!.exercises[index];

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        exercise.exerciseName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              Icons.repeat,
                              "Sets",
                              "${exercise.setsCompleted}",
                              Colors.blue,
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: _statCard(
                              Icons.fitness_center,
                              "Reps",
                              "${exercise.repsCompleted}",
                              Colors.green,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          Expanded(
                            child: _statCard(
                              Icons.timer,
                              "Duration",
                              "${exercise.durationMinutes} Min",
                              Colors.orange,
                            ),
                          ),

                          const SizedBox(width: 10),

                          Expanded(
                            child: _statCard(
                              Icons.local_fire_department,
                              "Calories",
                              "${exercise.caloriesBurned}",
                              Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 30),
        ],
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
        horizontal: 12,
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
        ),
      ),
    );
  }

  //--------------------------------------------------
  // Stat Card
  //--------------------------------------------------

  Widget _statCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 28,
          ),

          const SizedBox(height: 8),

          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  //--------------------------------------------------
  // Date Formatter
  //--------------------------------------------------

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  //--------------------------------------------------
  // Time Formatter
  //--------------------------------------------------

  String formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return "$hour:$minute";
  }
}