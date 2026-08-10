import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/streak/streak_history_response.dart';
import '../../services/api_service.dart';

class StreakHistoryScreen extends StatefulWidget {
  const StreakHistoryScreen({super.key});

  @override
  State<StreakHistoryScreen> createState() =>
      _StreakHistoryScreenState();
}

class _StreakHistoryScreenState
    extends State<StreakHistoryScreen> {
  //----------------------------------------------------------
  // API
  //----------------------------------------------------------

  final ApiService _api = ApiService();

  //----------------------------------------------------------
  // Variables
  //----------------------------------------------------------

  List<StreakHistoryResponse> history = [];

  bool isLoading = true;

  bool hasError = false;

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadHistory();
  }

  //----------------------------------------------------------
  // Load History
  //----------------------------------------------------------

  Future<void> loadHistory() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      history = await _api.getStreakHistory();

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
          "Streak History",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        elevation: 0,
      ),

      body: RefreshIndicator(
        onRefresh: loadHistory,
        child: Builder(
          builder: (context) {
            //--------------------------------------------------
            // Loading
            //--------------------------------------------------

            if (isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            //--------------------------------------------------
            // Error
            //--------------------------------------------------

            if (hasError) {
              return ListView(
                children: const [
                  SizedBox(height: 250),

                  Center(
                    child: Text(
                      "Failed to load streak history",
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              );
            }

            //--------------------------------------------------
            // Empty
            //--------------------------------------------------

            if (history.isEmpty) {
              return ListView(
                children: const [
                  SizedBox(height: 250),

                  Center(
                    child: Text(
                      "No history found.",
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              );
            }

            //--------------------------------------------------
            // History List
            //--------------------------------------------------

            return ListView.builder(
              padding: const EdgeInsets.all(16),

              itemCount: history.length,

              itemBuilder: (context, index) {
                final item = history[index];
                                return _HistoryCard(item: item);
              },
            );
          },
        ),
      ),
    );
  }
}
//----------------------------------------------------------
// History Card
//----------------------------------------------------------

class _HistoryCard extends StatelessWidget {
  final StreakHistoryResponse item;

  const _HistoryCard({
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            //------------------------------------------------
            // Header
            //------------------------------------------------

            Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      Colors.orange.shade100,
                  child: const Icon(
                    Icons.local_fire_department,
                    color: Colors.orange,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat(
                          "dd MMM yyyy",
                        ).format(item.date),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        "Healthy Streak : ${item.streakCount} Days",
                        style: TextStyle(
                          color:
                              Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: item
                            .healthyDayCompleted
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.healthyDayCompleted
                        ? "Completed"
                        : "Missed",
                    style: TextStyle(
                      fontWeight:
                          FontWeight.bold,
                      color: item
                              .healthyDayCompleted
                          ? Colors.green
                          : Colors.red,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const Divider(),

            const SizedBox(height: 10),
                        //------------------------------------------------
            // Activity Status
            //------------------------------------------------

            Row(
              children: [
                Expanded(
                  child: _StatusItem(
                    title: "Workout",
                    icon: Icons.fitness_center,
                    completed: item.workoutCompleted,
                    color: Colors.green,
                  ),
                ),

                Expanded(
                  child: _StatusItem(
                    title: "Water",
                    icon: Icons.water_drop,
                    completed: item.waterGoalCompleted,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _StatusItem(
                    title: "Weight",
                    icon: Icons.monitor_weight,
                    completed: item.weightLogged,
                    color: Colors.purple,
                  ),
                ),

                Expanded(
                  child: _StatusItem(
                    title: "Steps",
                    icon: Icons.directions_walk,
                    completed: item.stepGoalCompleted,
                    color: Colors.teal,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            //------------------------------------------------
            // Healthy Day Message
            //------------------------------------------------

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: item.healthyDayCompleted
                    ? Colors.green.shade50
                    : Colors.orange.shade50,
                borderRadius:
                    BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    item.healthyDayCompleted
                        ? Icons.verified
                        : Icons.warning_amber_rounded,
                    color: item.healthyDayCompleted
                        ? Colors.green
                        : Colors.orange,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      item.healthyDayCompleted
                          ? "Excellent! You completed all your health goals."
                          : "One or more daily goals were missed.",
                      style: TextStyle(
                        color: item.healthyDayCompleted
                            ? Colors.green.shade700
                            : Colors.orange.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
//----------------------------------------------------------
// Status Item
//----------------------------------------------------------

class _StatusItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool completed;
  final Color color;

  const _StatusItem({
    required this.title,
    required this.icon,
    required this.completed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        color: completed
            ? color.withOpacity(0.08)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: completed
              ? color.withOpacity(0.30)
              : Colors.grey.shade300,
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: completed
                ? color.withOpacity(.15)
                : Colors.grey.shade300,
            child: Icon(
              icon,
              color: completed
                  ? color
                  : Colors.grey,
              size: 24,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                completed
                    ? Icons.check_circle
                    : Icons.cancel,
                size: 16,
                color: completed
                    ? Colors.green
                    : Colors.red,
              ),

              const SizedBox(width: 4),

              Text(
                completed
                    ? "Done"
                    : "Missed",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: completed
                      ? Colors.green
                      : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}