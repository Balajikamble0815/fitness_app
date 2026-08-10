import 'package:flutter/material.dart';

import '../../models/progress_response.dart';
import '../../services/api_service.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  //------------------------------------------------------
  // API
  //------------------------------------------------------

  final ApiService apiService = ApiService();

  //------------------------------------------------------
  // Variables
  //------------------------------------------------------

  ProgressResponse? progress;

  bool isLoading = true;

  bool hasError = false;

  //------------------------------------------------------
  // Init
  //------------------------------------------------------

  @override
  void initState() {
    super.initState();
    loadProgress();
  }

  //------------------------------------------------------
  // Load Progress
  //------------------------------------------------------

  Future<void> loadProgress() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final data = await apiService.getProgress();

      setState(() {
        progress = data;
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

  //------------------------------------------------------
  // Refresh
  //------------------------------------------------------

  Future<void> refreshData() async {
    await loadProgress();
  }

  //------------------------------------------------------
  // Build
  //------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        title: const Text("Progress"),
        centerTitle: true,
      ),
      body: _buildBody(),
    );
  }

  //------------------------------------------------------
  // Body
  //------------------------------------------------------

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (hasError || progress == null) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: loadProgress,
          icon: const Icon(Icons.refresh),
          label: const Text("Retry"),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //------------------------------------------------------
            // Summary
            //------------------------------------------------------

            const Text(
              "Overview",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.15,
              children: [
                _summaryCard(
                  "Weight",
                  "${progress!.currentWeight.toStringAsFixed(0)} kg",
                  Icons.monitor_weight,
                  Colors.deepPurple,
                ),

                _summaryCard(
                  "BMI",
                  progress!.bmi.toStringAsFixed(1),
                  Icons.favorite,
                  Colors.red,
                ),

                _summaryCard(
                  "Workout Days",
                  progress!.totalWorkoutDays.toString(),
                  Icons.fitness_center,
                  Colors.green,
                ),

                _summaryCard(
                  "Calories",
                  progress!.totalCaloriesBurned.toString(),
                  Icons.local_fire_department,
                  Colors.orange,
                ),
              ],
            ),

            const SizedBox(height: 25),

            //------------------------------------------------------
            // Water Statistics
            //------------------------------------------------------

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Water Statistics",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Expanded(
                          child: _summaryItem(
                            "Today",
                            "${progress!.todayWaterLiters.toStringAsFixed(1)} L",
                            Colors.blue,
                          ),
                        ),

                        Expanded(
                          child: _summaryItem(
                            "Total",
                            "${progress!.totalWaterLiters.toStringAsFixed(1)} L",
                            Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            //------------------------------------------------------
            // Weekly Activity
            //------------------------------------------------------
                        const Text(
              "Weekly Activity",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: progress!.weeklyWorkouts.map((item) {
                    final double height =
                        item.count == 0 ? 20 : (item.count * 25).toDouble();

                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          item.count.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          width: 22,
                          height: height,
                          decoration: BoxDecoration(
                            color: item.count == 0
                                ? Colors.grey.shade300
                                : Colors.green,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          item.day,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: 25),

            //------------------------------------------------------
            // Workout Statistics
            //------------------------------------------------------

            const Text(
              "Workout Statistics",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    "Workouts",
                    progress!.totalWorkouts.toString(),
                    Icons.sports_gymnastics,
                    Colors.indigo,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _summaryCard(
                    "Avg Duration",
                    "${progress!.averageWorkoutDuration} min",
                    Icons.timer,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            //------------------------------------------------------
            // Recent Workouts
            //------------------------------------------------------

            const Text(
              "Recent Workouts",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),
                        //------------------------------------------------------
            // Recent Workouts List
            //------------------------------------------------------

            if (progress!.recentWorkouts.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Center(
                    child: Column(
                      children: const [
                        Icon(
                          Icons.fitness_center,
                          size: 60,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 15),
                        Text(
                          "No workouts found",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: progress!.recentWorkouts.length,
                itemBuilder: (context, index) {
                  final workout = progress!.recentWorkouts[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.green.shade100,
                        child: const Icon(
                          Icons.fitness_center,
                          color: Colors.green,
                        ),
                      ),
                      title: Text(
                        workout.workoutName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(workout.categoryName),
                          const SizedBox(height: 5),
                          Text(
                            "${workout.durationMinutes} mins • ${workout.caloriesBurned} kcal",
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            workout.status == "Completed"
                                ? Icons.check_circle
                                : Icons.pending,
                            color: workout.status == "Completed"
                                ? Colors.green
                                : Colors.orange,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            formatDate(workout.workoutDate),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  //------------------------------------------------------
  // Summary Card
  //------------------------------------------------------

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 10,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),

            const SizedBox(height: 12),

            Text(
              value,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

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

  //------------------------------------------------------
  // Summary Item
  //------------------------------------------------------

  Widget _summaryItem(
    String title,
    String value,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  //------------------------------------------------------
  // Format Date
  //------------------------------------------------------

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }
}