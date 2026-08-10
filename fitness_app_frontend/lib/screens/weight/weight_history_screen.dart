import 'package:flutter/material.dart';

import '../../models/weight_history_response.dart';
import '../../services/api_service.dart';
import 'add_weight_screen.dart';

class WeightHistoryScreen extends StatefulWidget {
  const WeightHistoryScreen({super.key});

  @override
  State<WeightHistoryScreen> createState() =>
      _WeightHistoryScreenState();
}

class _WeightHistoryScreenState
    extends State<WeightHistoryScreen> {
  final ApiService _api = ApiService();

  WeightHistoryResponse? history;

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

    history = await _api.getWeightHistory();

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

  //----------------------------------------------------------
  // Delete Weight
  //----------------------------------------------------------

  Future<void> deleteWeight(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Weight"),
        content: const Text(
          "Are you sure you want to delete this weight record?",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await _api.deleteWeight(id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Weight deleted successfully.",
          ),
        ),
      );

      loadHistory();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Failed to delete weight.",
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Weight History"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : history == null
              ? const Center(
                  child: Text("No Weight History"),
                )
              : RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      //--------------------------------------------------
                      // Summary
                      //--------------------------------------------------

                      Card(
                        elevation: 3,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              const Text(
                                "Weight Summary",
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 20),

                              Row(
                                children: [
                                  Expanded(
                                    child: _summaryCard(
                                      "Current",
                                      "${history!.currentWeight.toStringAsFixed(1)} kg",
                                      Icons.monitor_weight,
                                      Colors.blue,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _summaryCard(
                                      "Starting",
                                      "${history!.startingWeight.toStringAsFixed(1)} kg",
                                      Icons.flag,
                                      Colors.orange,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              Row(
                                children: [
                                  Expanded(
                                    child: _summaryCard(
                                      "Highest",
                                      "${history!.highestWeight.toStringAsFixed(1)} kg",
                                      Icons.arrow_upward,
                                      Colors.red,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: _summaryCard(
                                      "Lowest",
                                      "${history!.lowestWeight.toStringAsFixed(1)} kg",
                                      Icons.arrow_downward,
                                      Colors.green,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              _summaryCard(
                                "Total Change",
                                "${history!.totalWeightChange.toStringAsFixed(1)} kg",
                                history!
                                            .totalWeightChange <
                                        0
                                    ? Icons.trending_down
                                    : Icons.trending_up,
                                history!
                                            .totalWeightChange <
                                        0
                                    ? Colors.green
                                    : Colors.red,
                              ),

                              const SizedBox(height: 10),

                              Text(
                                "Total Entries : ${history!.totalEntries}",
                                style: const TextStyle(
                                  fontWeight:
                                      FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Weight History List
                      //--------------------------------------------------

                      const Text(
                        "History",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      ...history!.history.map(
                        (item) => Card(
                          margin:
                              const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding:
                                const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                //--------------------------------------------------
                                // Weight & BMI
                                //--------------------------------------------------

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.monitor_weight,
                                      color: Colors.blue,
                                    ),

                                    const SizedBox(width: 10),

                                    Expanded(
                                      child: Text(
                                        "${item.weight.toStringAsFixed(1)} kg",
                                        style:
                                            const TextStyle(
                                          fontSize: 20,
                                          fontWeight:
                                              FontWeight.bold,
                                        ),
                                      ),
                                    ),

                                    Chip(
                                      label: Text(
                                        "BMI ${item.bmi.toStringAsFixed(1)}",
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                //--------------------------------------------------
                                // Gain / Loss
                                //--------------------------------------------------

                                if (item.weightChange != null)
                                  Row(
                                    children: [
                                      Icon(
                                        item.isLoss
                                            ? Icons
                                                .trending_down
                                            : item.isGain
                                                ? Icons
                                                    .trending_up
                                                : Icons
                                                    .trending_flat,
                                        color: item.isLoss
                                            ? Colors.green
                                            : item.isGain
                                                ? Colors.red
                                                : Colors.grey,
                                      ),

                                      const SizedBox(
                                          width: 8),

                                      Text(
                                        "${item.weightChange!.toStringAsFixed(1)} kg",
                                        style:
                                            TextStyle(
                                          color:
                                              item.isLoss
                                                  ? Colors
                                                      .green
                                                  : item.isGain
                                                      ? Colors
                                                          .red
                                                      : Colors
                                                          .grey,
                                          fontWeight:
                                              FontWeight
                                                  .bold,
                                        ),
                                      ),
                                    ],
                                  ),

                                const SizedBox(height: 10),

                                //--------------------------------------------------
                                // Date
                                //--------------------------------------------------

                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today,
                                      size: 18,
                                    ),

                                    const SizedBox(width: 8),

                                    Text(
                                      item.recordedAt
                                          .toLocal()
                                          .toString(),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                //--------------------------------------------------
                                // Notes
                                //--------------------------------------------------

                                if (item.notes != null &&
                                    item.notes!
                                        .trim()
                                        .isNotEmpty)
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(
                                            top: 6),
                                    child: Text(
                                      item.notes!,
                                      style:
                                          const TextStyle(
                                        color:
                                            Colors.grey,
                                      ),
                                    ),
                                  ),

                                const Divider(
                                  height: 25,
                                ),

                                //--------------------------------------------------
                                // Actions
                                //--------------------------------------------------

                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.end,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color:
                                            Colors.orange,
                                      ),
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AddWeightScreen(
                                              weight: item,
                                            ),
                                          ),
                                        );

                                        loadHistory();
                                      },
                                    ),

                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          deleteWeight(item.id),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
      //----------------------------------------------------------
      // Floating Button
      //----------------------------------------------------------

      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const AddWeightScreen(),
            ),
          );

          loadHistory();
        },
        icon: const Icon(Icons.add),
        label: const Text("Add Weight"),
      ),
    );
  }

  //----------------------------------------------------------
  // Summary Card
  //----------------------------------------------------------

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 30,
            ),

            const SizedBox(height: 8),

            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 4),

            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}