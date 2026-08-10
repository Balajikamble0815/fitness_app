import 'package:fitness_app/models/stepscounter/step_history_response.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/api_service.dart';

class StepHistoryScreen extends StatefulWidget {
  const StepHistoryScreen({super.key});

  @override
  State<StepHistoryScreen> createState() =>
      _StepHistoryScreenState();
}

class _StepHistoryScreenState
    extends State<StepHistoryScreen> {
  final ApiService _api = ApiService();

  List<StepHistoryResponse> history = [];

  bool isLoading = true;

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
    });

    history = await _api.getStepHistory();

    setState(() {
      isLoading = false;
    });
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refresh() async {
    await loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Step History"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : history.isEmpty
              ? const Center(
                  child: Text(
                    "No step history found.",
                  ),
                )
              : RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView.builder(
                    padding:
                        const EdgeInsets.all(16),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history[index];

                      return Card(
                        elevation: 3,
                        margin:
                            const EdgeInsets.only(
                          bottom: 16,
                        ),
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                                  16),
                        ),
                        child: Padding(
                          padding:
                              const EdgeInsets.all(
                                  16),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                            children: [
                              //--------------------------------------------------
                              // Date
                              //--------------------------------------------------

                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 18,
                                    color:
                                        Colors.grey,
                                  ),

                                  const SizedBox(
                                      width: 8),

                                  Text(
                                    DateFormat(
                                      "dd MMM yyyy",
                                    ).format(
                                      item
                                          .recordedAt,
                                    ),
                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      fontSize: 16,
                                    ),
                                  ),

                                  const Spacer(),

                                  Chip(
                                    backgroundColor:
                                        item.goalCompleted
                                            ? Colors
                                                .green
                                            : Colors
                                                .orange,
                                    label: Text(
                                      item.goalCompleted
                                          ? "Goal Achieved"
                                          : "In Progress",
                                      style:
                                          const TextStyle(
                                        color: Colors
                                            .white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const Divider(
                                height: 25,
                              ),
                                                            //--------------------------------------------------
                              // Steps
                              //--------------------------------------------------

                              ListTile(
                                contentPadding:
                                    EdgeInsets.zero,
                                leading: const CircleAvatar(
                                  backgroundColor:
                                      Colors.green,
                                  child: Icon(
                                    Icons.directions_walk,
                                    color: Colors.white,
                                  ),
                                ),
                                title:
                                    const Text("Steps"),
                                trailing: Text(
                                  item.stepCount
                                      .toString(),
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),

                              //--------------------------------------------------
                              // Distance
                              //--------------------------------------------------

                              ListTile(
                                contentPadding:
                                    EdgeInsets.zero,
                                leading: const CircleAvatar(
                                  backgroundColor:
                                      Colors.blue,
                                  child: Icon(
                                    Icons.route,
                                    color: Colors.white,
                                  ),
                                ),
                                title: const Text(
                                    "Distance"),
                                trailing: Text(
                                  "${item.distanceKm.toStringAsFixed(2)} km",
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),

                              //--------------------------------------------------
                              // Calories
                              //--------------------------------------------------

                              ListTile(
                                contentPadding:
                                    EdgeInsets.zero,
                                leading: const CircleAvatar(
                                  backgroundColor:
                                      Colors.orange,
                                  child: Icon(
                                    Icons
                                        .local_fire_department,
                                    color: Colors.white,
                                  ),
                                ),
                                title: const Text(
                                    "Calories"),
                                trailing: Text(
                                  "${item.caloriesBurned.toStringAsFixed(0)} kcal",
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),

                              //--------------------------------------------------
                              // Goal
                              //--------------------------------------------------

                              ListTile(
                                contentPadding:
                                    EdgeInsets.zero,
                                leading: const CircleAvatar(
                                  backgroundColor:
                                      Colors.deepPurple,
                                  child: Icon(
                                    Icons.flag,
                                    color: Colors.white,
                                  ),
                                ),
                                title:
                                    const Text("Goal"),
                                trailing: Text(
                                  item.goal
                                      .toString(),
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              //--------------------------------------------------
                              // Progress
                              //--------------------------------------------------

                              LinearProgressIndicator(
                                value:
                                    item.progress /
                                        100,
                                minHeight: 10,
                                borderRadius:
                                    BorderRadius.circular(
                                        10),
                              ),

                              const SizedBox(height: 8),

                              Center(
                                child: Text(
                                  "${item.progress.toStringAsFixed(1)}% Completed",
                                  style:
                                      const TextStyle(
                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                              ),
                                                          ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}