import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/workout_chart_response.dart';
import '../../services/api_service.dart';

class WorkoutChart extends StatefulWidget {
  const WorkoutChart({super.key});

  @override
  State<WorkoutChart> createState() => _WorkoutChartState();
}

class _WorkoutChartState extends State<WorkoutChart> {
  final ApiService _api = ApiService();

  WorkoutChartResponse? response;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadChart();
  }

  //----------------------------------------------------------
  // Load Chart
  //----------------------------------------------------------

  Future<void> loadChart() async {
    setState(() {
      isLoading = true;
    });

    response = await _api.getWorkoutChart();

    setState(() {
      isLoading = false;
    });
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refresh() async {
    await loadChart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Workout Chart"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : response == null
              ? const Center(
                  child: Text("No Data"),
                )
              : RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      //--------------------------------------------------
                      // Total Workouts
                      //--------------------------------------------------

                      Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.fitness_center,
                                color: Colors.blue,
                                size: 50,
                              ),

                              const SizedBox(height: 10),

                              Text(
                                response!.data
                                    .fold<double>(
                                      0,
                                      (sum, item) =>
                                          sum + item.value,
                                    )
                                    .toStringAsFixed(0),
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 6),

                              const Text(
                                "Completed Workouts (30 Days)",
                                style: TextStyle(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Workout Bar Chart
                      //--------------------------------------------------

                      SizedBox(
                        height: 320,
                        child: BarChart(
                          BarChartData(
                            alignment:
                                BarChartAlignment.spaceAround,

                            borderData:
                                FlBorderData(show: false),

                            gridData:
                                const FlGridData(show: true),

                            barTouchData:
                                BarTouchData(enabled: true),

                            titlesData: FlTitlesData(
                              topTitles: const AxisTitles(
                                sideTitles:
                                    SideTitles(
                                  showTitles: false,
                                ),
                              ),

                              rightTitles:
                                  const AxisTitles(
                                sideTitles:
                                    SideTitles(
                                  showTitles: false,
                                ),
                              ),

                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  reservedSize: 40,
                                ),
                              ),

                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  interval: 5,
                                  getTitlesWidget:
                                      (value, meta) {
                                    if (value >= 0 &&
                                        value <
                                            response!
                                                .data.length) {
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(
                                                top: 8),
                                        child: Text(
                                          response!
                                              .data[value
                                                  .toInt()]
                                              .label,
                                          style:
                                              const TextStyle(
                                            fontSize: 10,
                                          ),
                                        ),
                                      );
                                    }

                                    return const SizedBox();
                                  },
                                ),
                              ),
                            ),

                            barGroups: response!
                                .data
                                .asMap()
                                .entries
                                .map(
                                  (entry) =>
                                      BarChartGroupData(
                                    x: entry.key,
                                    barRods: [
                                      BarChartRodData(
                                        toY: entry
                                            .value.value,
                                        width: 12,
                                        borderRadius:
                                            BorderRadius
                                                .circular(4),
                                      ),
                                    ],
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                                          ],
                  ),
                ),
    );
  }
}