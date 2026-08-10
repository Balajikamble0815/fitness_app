import 'package:flutter/material.dart';

import '../../models/exercise.dart';
import '../../models/start_workout_request.dart';
import '../../models/start_workout_response.dart';
import '../../services/api_service.dart';
import '../workout/workout_session_screen.dart';

class ExerciseDetailScreen extends StatefulWidget {
  final Exercise exercise;

  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
  });

  @override
  State<ExerciseDetailScreen> createState() =>
      _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState
    extends State<ExerciseDetailScreen> {
  //--------------------------------------------------------
  // API
  //--------------------------------------------------------

  final ApiService apiService = ApiService();

  //--------------------------------------------------------
  // Variables
  //--------------------------------------------------------

  bool isStartingWorkout = false;

  //--------------------------------------------------------
  // Start Workout
  //--------------------------------------------------------

  Future<void> startWorkout() async {
    setState(() {
      isStartingWorkout = true;
    });

    final request = StartWorkoutRequest(
      workoutCategoryId: widget.exercise.workoutCategoryId,
      workoutName: widget.exercise.name,
      notes: null,
    );

    StartWorkoutResponse? response =
        await apiService.startWorkout(request);

    setState(() {
      isStartingWorkout = false;
    });

    if (!mounted) return;

    if (response == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to start workout."),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutSessionScreen(
          workoutId: response.id,
          categoryId: widget.exercise.workoutCategoryId,
          workoutName: widget.exercise.name,
        ),
      ),
    );
  }

  //--------------------------------------------------------
  // UI
  //--------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final exercise = widget.exercise;

    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        title: Text(exercise.name),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                        //--------------------------------------------------------
            // Exercise Image
            //--------------------------------------------------------

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                exercise.imageUrl ?? "",
                width: double.infinity,
                height: 240,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    height: 240,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.fitness_center,
                      size: 70,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 25),

            //--------------------------------------------------------
            // Exercise Name
            //--------------------------------------------------------

            Text(
              exercise.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            //--------------------------------------------------------
            // Description
            //--------------------------------------------------------

            Text(
              exercise.description ?? "No description available.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 30),

            //--------------------------------------------------------
            // Exercise Statistics
            //--------------------------------------------------------

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.2,
              children: [
                _infoCard(
                  Icons.repeat,
                  "Sets",
                  "${exercise.sets}",
                  Colors.blue,
                ),
                _infoCard(
                  Icons.fitness_center,
                  "Reps",
                  "${exercise.reps}",
                  Colors.green,
                ),
                _infoCard(
                  Icons.timer,
                  "Duration",
                  "${exercise.durationMinutes} Min",
                  Colors.orange,
                ),
                _infoCard(
                  Icons.local_fire_department,
                  "Calories",
                  "${exercise.caloriesBurned}",
                  Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 25),

            //--------------------------------------------------------
            // Difficulty
            //--------------------------------------------------------

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 15,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: _difficultyColor(exercise.difficulty)
                    .withOpacity(.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.bar_chart,
                    color: _difficultyColor(exercise.difficulty),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Difficulty : ${exercise.difficulty}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: _difficultyColor(exercise.difficulty),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 35),
                        //--------------------------------------------------------
            // Start Workout Button
            //--------------------------------------------------------

            SizedBox(
              width: double.infinity,
              height: 58,
              child: ElevatedButton.icon(
                onPressed: isStartingWorkout ? null : startWorkout,
                icon: isStartingWorkout
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                      ),
                label: Text(
                  isStartingWorkout
                      ? "Starting..."
                      : "START WORKOUT",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  //--------------------------------------------------------
  // Info Card
  //--------------------------------------------------------

  Widget _infoCard(
    IconData icon,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 34,
          ),

          const SizedBox(height: 10),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),

          const SizedBox(height: 5),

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

  //--------------------------------------------------------
  // Difficulty Color
  //--------------------------------------------------------

  Color _difficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case "beginner":
        return Colors.green;

      case "intermediate":
        return Colors.orange;

      case "advanced":
        return Colors.red;

      default:
        return Colors.blueGrey;
    }
  }
}