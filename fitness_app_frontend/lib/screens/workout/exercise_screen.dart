import 'package:flutter/material.dart';

import '../../models/exercise.dart';
import '../../services/api_service.dart';
import 'exercise_detail_screen.dart';

class ExerciseScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;

  const ExerciseScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final ApiService apiService = ApiService();

  bool isLoading = true;
  bool hasError = false;

  List<Exercise> exercises = [];

  @override
  void initState() {
    super.initState();
    loadExercises();
  }

  Future<void> loadExercises() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final data = await apiService.getExercisesByCategory(widget.categoryId);

      setState(() {
        exercises = data;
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

  Future<void> refreshData() async {
    await loadExercises();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        title: Text(widget.categoryName),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (hasError) {
      return Center(
        child: ElevatedButton(
          onPressed: loadExercises,
          child: const Text("Retry"),
        ),
      );
    }

    if (exercises.isEmpty) {
      return const Center(
        child: Text(
          "No Exercises Found",
          style: TextStyle(fontSize: 18),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final exercise = exercises[index];

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExerciseDetailScreen(
                      exercise: exercise,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        exercise.imageUrl ?? "",
                        width: 90,
                        height: 90,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Container(
                            width: 90,
                            height: 90,
                            color: Colors.grey.shade200,
                            child: const Icon(
                              Icons.fitness_center,
                              size: 35,
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exercise.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            exercise.description ?? "",
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                avatar: const Icon(
                                  Icons.repeat,
                                  size: 18,
                                ),
                                label: Text("${exercise.sets} Sets"),
                              ),
                              Chip(
                                avatar: const Icon(
                                  Icons.fitness_center,
                                  size: 18,
                                ),
                                label: Text("${exercise.reps} Reps"),
                              ),
                              Chip(
                                avatar: const Icon(
                                  Icons.timer,
                                  size: 18,
                                ),
                                label: Text(
                                    "${exercise.durationMinutes} Min"),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 18,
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
}