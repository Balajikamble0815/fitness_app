import 'package:flutter/material.dart';

import '../../models/exercise.dart';
import '../../models/start_workout_request.dart';
import '../../models/start_workout_response.dart';
import '../../services/api_service.dart';
import '../workout/workout_session_screen.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;

  ExerciseDetailScreen({super.key, required this.exercise});

  final ApiService apiService = ApiService();
  Color get _difficultyColor => _colorForDifficulty(exercise.difficulty);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              background: _ExerciseHeroImage(imageUrl: exercise.imageUrl),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      Chip(
                        avatar: const Icon(
                          Icons.fitness_center,
                          color: Colors.white,
                          size: 18,
                        ),
                        backgroundColor: Colors.green,
                        side: BorderSide.none,
                        label: Text(
                          exercise.workoutCategory,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Chip(
                        avatar: const Icon(
                          Icons.star,
                          color: Colors.white,
                          size: 18,
                        ),
                        backgroundColor: _difficultyColor,
                        side: BorderSide.none,
                        label: Text(
                          exercise.difficulty,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  const _SectionTitle("Description"),
                  const SizedBox(height: 10),
                  Text(
                    exercise.description ?? "No description available.",
                    style: const TextStyle(
                      fontSize: 15.5,
                      height: 1.5,
                      color: Colors.black87,
                    ),
                  ),

                  const SizedBox(height: 28),

                  const _SectionTitle("Workout Details"),
                  const SizedBox(height: 14),

                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.35,
                    children: [
                      _DetailCard(
                        icon: Icons.repeat,
                        title: "Sets",
                        value: "${exercise.sets}",
                        color: Colors.green,
                      ),
                      _DetailCard(
                        icon: Icons.fitness_center,
                        title: "Reps",
                        value: "${exercise.reps}",
                        color: Colors.blue,
                      ),
                      _DetailCard(
                        icon: Icons.timer,
                        title: "Duration",
                        value: "${exercise.durationMinutes} Min",
                        color: Colors.orange,
                      ),
                      _DetailCard(
                        icon: Icons.local_fire_department,
                        title: "Calories",
                        value: "${exercise.caloriesBurned}",
                        color: Colors.red,
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: _difficultyColor.withOpacity(.12),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: _difficultyColor,
                          child: const Icon(Icons.star, color: Colors.white),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Difficulty",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                exercise.difficulty,
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                  color: _difficultyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final request = StartWorkoutRequest(
                          workoutCategoryId: exercise.workoutCategoryId,
                          workoutName: exercise.name,
                          notes: "",
                        );

                        StartWorkoutResponse? response = await apiService
                            .startWorkout(request);

                        if (response == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Unable to start workout"),
                            ),
                          );
                          return;
                        }

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WorkoutSessionScreen(
                              workoutId: response.id,
                              categoryId: exercise.workoutCategoryId,
                              workoutName: exercise.name,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text("START WORKOUT"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Color _colorForDifficulty(String difficulty) {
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

class _ExerciseHeroImage extends StatelessWidget {
  const _ExerciseHeroImage({required this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    return hasImage
        ? Image.network(
            imageUrl!,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return Container(
                color: Colors.grey.shade300,
                child: const Center(child: CircularProgressIndicator()),
              );
            },
            errorBuilder: (context, error, stackTrace) => _placeholder(),
          )
        : _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: Colors.grey.shade300,
      child: const Center(
        child: Icon(Icons.fitness_center, size: 90, color: Colors.grey),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(.10),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
