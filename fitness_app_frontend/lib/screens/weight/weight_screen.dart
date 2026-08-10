import 'package:flutter/material.dart';

import '../../models/weight_dashboard_response.dart';
import '../../services/api_service.dart';
import 'add_weight_screen.dart';
import 'weight_history_screen.dart';

class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  final ApiService _api = ApiService();

  WeightDashboardResponse? dashboard;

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

    dashboard = await _api.getWeightDashboard();

    setState(() {
      isLoading = false;
    });
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refresh() async {
    await loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weight Tracker"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WeightHistoryScreen(),
                ),
              );

              loadDashboard();
            },
          )
        ],
      ),

      //----------------------------------------------------------
      // Loading
      //----------------------------------------------------------

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )

          //----------------------------------------------------------
          // No Data
          //----------------------------------------------------------

          : dashboard == null
              ? const Center(
                  child: Text("No Weight Data"),
                )

              //----------------------------------------------------------
              // Dashboard
              //----------------------------------------------------------

              : RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    padding: const EdgeInsets.all(16),

                    children: [
                      //--------------------------------------------------
                      // Current Weight
                      //--------------------------------------------------

                      Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.monitor_weight,
                                size: 60,
                                color: Colors.blue,
                              ),

                              const SizedBox(height: 10),

                              const Text(
                                "Current Weight",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                "${dashboard!.currentWeight.toStringAsFixed(1)} kg",
                                style: const TextStyle(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      //--------------------------------------------------
                      // BMI & Goal
                      //--------------------------------------------------

                      Row(
                        children: [
                          Expanded(
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.favorite,
                                      color: Colors.red,
                                    ),

                                    const SizedBox(height: 8),

                                    const Text("BMI"),

                                    const SizedBox(height: 6),

                                    Text(
                                      dashboard!.bmi
                                          .toStringAsFixed(2),
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Card(
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.flag,
                                      color: Colors.green,
                                    ),

                                    const SizedBox(height: 8),

                                    const Text("Goal"),

                                    const SizedBox(height: 6),

                                    Text(
                                      "${dashboard!.goalWeight.toStringAsFixed(1)} kg",
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),
                                            //--------------------------------------------------
                      // Weight Progress
                      //--------------------------------------------------

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Weight Progress",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 20),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _infoCard(
                                    "Remaining",
                                    "${dashboard!.weightRemaining.toStringAsFixed(1)} kg",
                                    Icons.track_changes,
                                    Colors.orange,
                                  ),
                                  _infoCard(
                                    "Entries",
                                    dashboard!.totalEntries.toString(),
                                    Icons.list_alt,
                                    Colors.indigo,
                                  ),
                                ],
                              ),

                              const SizedBox(height: 18),

                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _infoCard(
                                    "Highest",
                                    "${dashboard!.highestWeight.toStringAsFixed(1)} kg",
                                    Icons.arrow_upward,
                                    Colors.red,
                                  ),
                                  _infoCard(
                                    "Lowest",
                                    "${dashboard!.lowestWeight.toStringAsFixed(1)} kg",
                                    Icons.arrow_downward,
                                    Colors.green,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Weekly / Monthly Change
                      //--------------------------------------------------

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: ListTile(
                                      leading: const Icon(
                                        Icons.calendar_view_week,
                                        color: Colors.blue,
                                      ),
                                      title: const Text(
                                          "Weekly Change"),
                                      subtitle: Text(
                                        "${dashboard!.weeklyWeightChange.toStringAsFixed(1)} kg",
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const Divider(),

                              Row(
                                children: [
                                  Expanded(
                                    child: ListTile(
                                      leading: const Icon(
                                        Icons.calendar_month,
                                        color: Colors.deepPurple,
                                      ),
                                      title: const Text(
                                          "Monthly Change"),
                                      subtitle: Text(
                                        "${dashboard!.monthlyWeightChange.toStringAsFixed(1)} kg",
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Trend
                      //--------------------------------------------------

                      Card(
                        color: dashboard!.trend == "Loss"
                            ? Colors.green.shade50
                            : dashboard!.trend == "Gain"
                                ? Colors.orange.shade50
                                : Colors.grey.shade100,
                        child: ListTile(
                          leading: Icon(
                            dashboard!.trend == "Loss"
                                ? Icons.trending_down
                                : dashboard!.trend == "Gain"
                                    ? Icons.trending_up
                                    : Icons.trending_flat,
                            color: dashboard!.trend == "Loss"
                                ? Colors.green
                                : dashboard!.trend == "Gain"
                                    ? Colors.orange
                                    : Colors.grey,
                          ),
                          title: const Text("Current Trend"),
                          subtitle: Text(dashboard!.trend),
                        ),
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Last Updated
                      //--------------------------------------------------

                      Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.schedule,
                            color: Colors.blue,
                          ),
                          title: const Text("Last Updated"),
                          subtitle: Text(
                            dashboard!.lastUpdated == null
                                ? "-"
                                : dashboard!.lastUpdated!
                                    .toLocal()
                                    .toString(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),
                                            //--------------------------------------------------
                      // Buttons
                      //--------------------------------------------------

                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.history),
                          label: const Text(
                            "View Weight History",
                            style: TextStyle(fontSize: 16),
                          ),
                          onPressed: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const WeightHistoryScreen(),
                              ),
                            );

                            loadDashboard();
                          },
                        ),
                      ),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),

      //----------------------------------------------------------
      // Floating Button
      //----------------------------------------------------------

      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text("Add Weight"),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddWeightScreen(),
            ),
          );

          loadDashboard();
        },
      ),
    );
  }

  //----------------------------------------------------------
  // Reusable Info Card
  //----------------------------------------------------------

  Widget _infoCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return SizedBox(
      width: 150,
      child: Card(
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 10,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: color,
                size: 30,
              ),

              const SizedBox(height: 10),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 6),

              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}