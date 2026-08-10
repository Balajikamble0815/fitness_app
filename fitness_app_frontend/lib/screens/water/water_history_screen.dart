import 'package:flutter/material.dart';

import '../../models/water_history.dart';
import '../../services/api_service.dart';

class WaterHistoryScreen extends StatefulWidget {
  const WaterHistoryScreen({super.key});

  @override
  State<WaterHistoryScreen> createState() =>
      _WaterHistoryScreenState();
}

class _WaterHistoryScreenState
    extends State<WaterHistoryScreen> {
  //-------------------------------------------------------
  // API
  //-------------------------------------------------------

  final ApiService apiService = ApiService();

  //-------------------------------------------------------
  // Variables
  //-------------------------------------------------------

  List<WaterHistory> history = [];

  bool isLoading = true;

  bool hasError = false;

  //-------------------------------------------------------
  // Init
  //-------------------------------------------------------

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  //-------------------------------------------------------
  // Load History
  //-------------------------------------------------------

  Future<void> loadHistory() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final data = await apiService.getWaterHistory();

      setState(() {
        history = data;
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

  //-------------------------------------------------------
  // Refresh
  //-------------------------------------------------------

  Future<void> refreshData() async {
    await loadHistory();
  }

  //-------------------------------------------------------
  // Build
  //-------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        title: const Text("Water History"),
        centerTitle: true,
      ),

      body: _buildBody(),
    );
  }

  //-------------------------------------------------------
  // Body
  //-------------------------------------------------------

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (hasError) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: loadHistory,
          icon: const Icon(Icons.refresh),
          label: const Text("Retry"),
        ),
      );
    }

    if (history.isEmpty) {
      return const Center(
        child: Text(
          "No Water History Found",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refreshData,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        itemBuilder: (context, index) {
          final day = history[index];

          // Part 2 starts here...
                    return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              childrenPadding: const EdgeInsets.fromLTRB(
                18,
                0,
                18,
                18,
              ),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor: Colors.blue.shade100,
                child: const Icon(
                  Icons.water_drop,
                  color: Colors.blue,
                ),
              ),
              title: Text(
                formatDate(day.date),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value: day.progress.clamp(0.0, 1.0),
                      minHeight: 8,
                      borderRadius:
                          BorderRadius.circular(20),
                      backgroundColor:
                          Colors.grey.shade300,
                      valueColor:
                          AlwaysStoppedAnimation<Color>(
                        day.goalCompleted
                            ? Colors.green
                            : Colors.blue,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "${day.consumedML} / ${day.goalML} ml",
                      style: TextStyle(
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              trailing: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Text(
                    "${day.percentage.toStringAsFixed(0)}%",
                    style: TextStyle(
                      color: day.goalCompleted
                          ? Colors.green
                          : Colors.blue,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const Text(
                    "Completed",
                    style: TextStyle(fontSize: 11),
                  ),
                ],
              ),
              children: [
                const Divider(),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        "Goal",
                        "${day.goalML} ml",
                        Icons.flag,
                        Colors.blue,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: _summaryCard(
                        "Consumed",
                        "${day.consumedML} ml",
                        Icons.water_drop,
                        Colors.green,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        "Remaining",
                        "${day.remainingML} ml",
                        Icons.opacity,
                        Colors.orange,
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: _summaryCard(
                        "Entries",
                        "${day.totalEntries}",
                        Icons.format_list_numbered,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Water Intake Entries",
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                                if (day.intakes.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        "No water intake records",
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics:
                        const NeverScrollableScrollPhysics(),
                    itemCount: day.intakes.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 20),
                    itemBuilder: (context, intakeIndex) {
                      final intake = day.intakes[intakeIndex];

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor:
                              Colors.blue.shade50,
                          child: const Icon(
                            Icons.water_drop,
                            color: Colors.blue,
                          ),
                        ),
                        title: Text(
                          "${intake.amountML} ml",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          intake.notes == null ||
                                  intake.notes!.isEmpty
                              ? "Water Intake"
                              : intake.notes!,
                        ),
                        trailing: Text(
                          formatTime(intake.intakeTime),
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  //-------------------------------------------------------
  // Summary Card
  //-------------------------------------------------------

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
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

          const SizedBox(height: 10),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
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

  //-------------------------------------------------------
  // Format Date
  //-------------------------------------------------------

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  //-------------------------------------------------------
  // Format Time
  //-------------------------------------------------------

  String formatTime(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute =
        date.minute.toString().padLeft(2, '0');

    return "$hour:$minute";
  }
}