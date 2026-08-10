import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/add_workout_exercise_request.dart';
import '../../models/exercise.dart';
import '../../services/api_service.dart';

class WorkoutSessionScreen extends StatefulWidget {
  final String workoutId;
  final int categoryId;
  final String workoutName;

  const WorkoutSessionScreen({
    super.key,
    required this.workoutId,
    required this.categoryId,
    required this.workoutName,
  });

  @override
  State<WorkoutSessionScreen> createState() =>
      _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState
    extends State<WorkoutSessionScreen> {
  //--------------------------------------------------
  // API
  //--------------------------------------------------

  final ApiService apiService = ApiService();

  //--------------------------------------------------
  // Variables
  //--------------------------------------------------

  List<Exercise> exercises = [];

  bool isLoading = true;

  bool isSaving = false;

  int currentExerciseIndex = 0;

  int elapsedSeconds = 0;

  Timer? timer;

  //--------------------------------------------------
  // Current Exercise
  //--------------------------------------------------

  Exercise get currentExercise =>
      exercises[currentExerciseIndex];

  //--------------------------------------------------
  // Init
  //--------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadExercises();

    startTimer();
  }

  //--------------------------------------------------
  // Dispose
  //--------------------------------------------------

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  //--------------------------------------------------
  // Timer
  //--------------------------------------------------

  void startTimer() {
    timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) {
        if (!mounted) return;

        setState(() {
          elapsedSeconds++;
        });
      },
    );
  }

  //--------------------------------------------------
  // Format Time
  //--------------------------------------------------

  String formatTime() {
    final hours =
        (elapsedSeconds ~/ 3600).toString().padLeft(2, '0');

    final minutes =
        ((elapsedSeconds % 3600) ~/ 60).toString().padLeft(2, '0');

    final seconds =
        (elapsedSeconds % 60).toString().padLeft(2, '0');

    return "$hours:$minutes:$seconds";
  }

  //--------------------------------------------------
  // Load Exercises
  //--------------------------------------------------

  Future<void> loadExercises() async {
    final data = await apiService.getExercisesByCategory(
      widget.categoryId,
    );

    setState(() {
      exercises = data;
      isLoading = false;
    });
  }

  //--------------------------------------------------
  // Complete Exercise
  //--------------------------------------------------

  Future<void> completeExercise() async {
    setState(() {
      isSaving = true;
    });

    final request = AddWorkoutExerciseRequest(
      userWorkoutId: widget.workoutId,
      exerciseId: currentExercise.id,
      setsCompleted: currentExercise.sets,
      repsCompleted: currentExercise.reps,
      weightUsed: 0,
      durationMinutes: currentExercise.durationMinutes,
      caloriesBurned: currentExercise.caloriesBurned,
    );

    final success =
        await apiService.addWorkoutExercise(request);

    setState(() {
      isSaving = false;
    });

    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to save exercise."),
        ),
      );
      return;
    }
if (!mounted) return;

await nextExercise();
    // Part 2 will continue from here...
  }

  //--------------------------------------------------
  // Build
  //--------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.workoutName),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
                            //--------------------------------------------------
              // Progress
              //--------------------------------------------------

              LinearProgressIndicator(
                value: (currentExerciseIndex + 1) / exercises.length,
                minHeight: 8,
                borderRadius: BorderRadius.circular(20),
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Exercise ${currentExerciseIndex + 1} of ${exercises.length}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    formatTime(),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              //--------------------------------------------------
              // Exercise Image
              //--------------------------------------------------

              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.network(
                  currentExercise.imageUrl ?? "",
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    return Container(
                      height: 220,
                      width: double.infinity,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.fitness_center,
                        size: 70,
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              //--------------------------------------------------
              // Exercise Name
              //--------------------------------------------------

              Text(
                currentExercise.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                currentExercise.description ?? "",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 15,
                ),
              ),

              const SizedBox(height: 30),

              //--------------------------------------------------
              // Stats
              //--------------------------------------------------

              Expanded(
                child: GridView.count(
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.25,
                  children: [
                    _statCard(
                      Icons.repeat,
                      "Sets",
                      "${currentExercise.sets}",
                      Colors.blue,
                    ),
                    _statCard(
                      Icons.fitness_center,
                      "Reps",
                      "${currentExercise.reps}",
                      Colors.green,
                    ),
                    _statCard(
                      Icons.timer,
                      "Duration",
                      "${currentExercise.durationMinutes} Min",
                      Colors.orange,
                    ),
                    _statCard(
                      Icons.local_fire_department,
                      "Calories",
                      "${currentExercise.caloriesBurned}",
                      Colors.red,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
                            //--------------------------------------------------
              // Complete Exercise Button
              //--------------------------------------------------

              SizedBox(
                width: double.infinity,
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : completeExercise,
                  icon: isSaving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                        ),
                  label: Text(
                    isSaving
                        ? "Saving..."
                        : currentExerciseIndex == exercises.length - 1
                            ? "Finish Workout"
                            : "Complete Exercise",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //--------------------------------------------------
  // Continue Workout
  //--------------------------------------------------

  Future<void> nextExercise() async {
    if (currentExerciseIndex < exercises.length - 1) {
      setState(() {
        currentExerciseIndex++;
      });
      return;
    }

    timer?.cancel();

    final success = await apiService.finishWorkout(
      widget.workoutId,
      "Workout Completed",
    );

    if (!mounted) return;

    if (success) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Center(
            child: Text(
              "🎉 Workout Completed",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 80,
                color: Colors.orange,
              ),
              const SizedBox(height: 20),
              Text(
                widget.workoutName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Workout Time : ${formatTime()}",
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: const Text("Done"),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
              ),
            )
          ],
        ),
      );
    }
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
}