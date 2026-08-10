import 'package:flutter/material.dart';

import '../../models/create_water_intake_request.dart';
import '../../models/today_water.dart';
import '../../services/api_service.dart';
import 'water_history_screen.dart';

class WaterScreen extends StatefulWidget {
  const WaterScreen({super.key});

  @override
  State<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends State<WaterScreen> {
  //-------------------------------------------------------
  // API
  //-------------------------------------------------------

  final ApiService apiService = ApiService();

  //-------------------------------------------------------
  // Variables
  //-------------------------------------------------------

  TodayWater? todayWater;

  bool isLoading = true;

  bool isAdding = false;

  bool hasError = false;

  //-------------------------------------------------------
  // Init
  //-------------------------------------------------------

  @override
  void initState() {
    super.initState();
    loadTodayWater();
  }

  //-------------------------------------------------------
  // Load Today's Water
  //-------------------------------------------------------

  Future<void> loadTodayWater() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final data = await apiService.getTodayWater();

      setState(() {
        todayWater = data;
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
    await loadTodayWater();
  }

  //-------------------------------------------------------
  // Add Water
  //-------------------------------------------------------

  Future<void> addWater(int amount) async {
    setState(() {
      isAdding = true;
    });

    final success = await apiService.addWaterIntake(
      CreateWaterIntakeRequest(
        amountML: amount,
      ),
    );

    setState(() {
      isAdding = false;
    });

    if (success) {
      await loadTodayWater();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("$amount ml added successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to add water"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  //-------------------------------------------------------
  // Delete Water
  //-------------------------------------------------------

  Future<void> deleteWater(String id) async {
    final success = await apiService.deleteWaterIntake(id);

    if (success) {
      await loadTodayWater();
    }
  }

  //-------------------------------------------------------
  // Open History
  //-------------------------------------------------------

  void openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const WaterHistoryScreen(),
      ),
    );
  }
Future<void> showCustomWaterDialog() async {
  final amountController = TextEditingController();
  final notesController = TextEditingController();

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(25),
      ),
    ),
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Add Custom Water Intake",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Amount (ml)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: "Notes (Optional)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: const Text("Add Water"),
                onPressed: () async {
                  final amount =
                      int.tryParse(amountController.text);

                  if (amount == null || amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text("Enter a valid amount."),
                      ),
                    );
                    return;
                  }

                  Navigator.pop(context);

                  final success =
                      await apiService.addWaterIntake(
                    CreateWaterIntakeRequest(
                      amountML: amount,
                      notes: notesController.text.trim(),
                      intakeTime: DateTime.now(),
                    ),
                  );

                  if (success) {
                    await loadTodayWater();
                  }
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}
  //-------------------------------------------------------
  // Build
  //-------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        title: const Text("Water Intake"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: openHistory,
          )
        ],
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

    if (hasError || todayWater == null) {
      return Center(
        child: ElevatedButton.icon(
          onPressed: loadTodayWater,
          icon: const Icon(Icons.refresh),
          label: const Text("Retry"),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
                        //-------------------------------------------------------
            // Water Progress Card
            //-------------------------------------------------------

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(
                      Icons.water_drop,
                      color: Colors.blue,
                      size: 60,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      "Today's Water Intake",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 180,
                      width: 180,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            height: 180,
                            width: 180,
                            child: CircularProgressIndicator(
                              strokeWidth: 12,
                              value: todayWater!.progress.clamp(0.0, 1.0),
                              backgroundColor: Colors.grey.shade300,
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(
                                Colors.blue,
                              ),
                            ),
                          ),

                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "${todayWater!.consumedML} ml",
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                "Goal ${todayWater!.goalML} ml",
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                ),
                              ),

                              const SizedBox(height: 6),

                              Text(
                                "${todayWater!.percentage.toStringAsFixed(1)}%",
                                style: const TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceAround,
                      children: [
                        _summaryItem(
                          "Remaining",
                          "${todayWater!.remainingML} ml",
                          Colors.orange,
                        ),
                        _summaryItem(
                          "Entries",
                          "${todayWater!.totalEntries}",
                          Colors.green,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            //-------------------------------------------------------
            // Quick Add
            //-------------------------------------------------------

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Quick Add",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),

            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 2.2,
             children: [
  _quickAddButton(250),
  _quickAddButton(500),
  _quickAddButton(750),
  _quickAddButton(1000),
  _customWaterButton(),
],
            ),

            const SizedBox(height: 25),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Today's Intake",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),
                        //-------------------------------------------------------
            // Today's Intake List
            //-------------------------------------------------------

            if (todayWater!.intakes.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Column(
                  children: [
                    Icon(
                      Icons.water_drop_outlined,
                      size: 60,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text(
                      "No water intake today",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: todayWater!.intakes.length,
                itemBuilder: (context, index) {
                  final water = todayWater!.intakes[index];

                  return Dismissible(
                    key: ValueKey(water.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.only(right: 20),
                      alignment: Alignment.centerRight,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.delete,
                        color: Colors.white,
                      ),
                    ),
                    onDismissed: (_) {
                      deleteWater(water.id);
                    },
                    child: Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: const Icon(
                            Icons.water_drop,
                            color: Colors.blue,
                          ),
                        ),
                        title: Text(
                          "${water.amountML} ml",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          water.notes?.isNotEmpty == true
                              ? water.notes!
                              : "Water Intake",
                        ),
                        trailing: Text(
                          formatTime(water.intakeTime),
                        ),
                      ),
                    ),
                  );
                },
              ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: openHistory,
                icon: const Icon(Icons.history),
                label: const Text("View Water History"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  //-------------------------------------------------------
  // Quick Add Button
  //-------------------------------------------------------

  Widget _quickAddButton(int amount) {
    return SizedBox(
      height: 55,
      child: ElevatedButton.icon(
        onPressed: isAdding ? null : () => addWater(amount),
        icon: const Icon(Icons.add),
        label: Text("$amount ml"),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
Widget _customWaterButton() {
  return SizedBox(
    height: 55,
    child: ElevatedButton.icon(
      onPressed: showCustomWaterDialog,
      icon: const Icon(Icons.edit),
      label: const Text("Custom"),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
  );
}
  //-------------------------------------------------------
  // Summary Item
  //-------------------------------------------------------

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
            color: color,
            fontWeight: FontWeight.bold,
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

  //-------------------------------------------------------
  // Format Time
  //-------------------------------------------------------

  String formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');

    return "$hour:$minute";
  }
}