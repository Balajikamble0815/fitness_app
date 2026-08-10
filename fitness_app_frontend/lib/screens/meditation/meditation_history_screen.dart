import 'package:flutter/material.dart';

import '../../models/meditation/meditation_history.dart';
import '../../services/meditation_service.dart';

class MeditationHistoryScreen extends StatefulWidget {
  const MeditationHistoryScreen({super.key});

  @override
  State<MeditationHistoryScreen> createState() =>
      _MeditationHistoryScreenState();
}

class _MeditationHistoryScreenState
    extends State<MeditationHistoryScreen> {
  //----------------------------------------------------------
  // Service
  //----------------------------------------------------------

  final MeditationService _service = MeditationService();

  //----------------------------------------------------------
  // Data
  //----------------------------------------------------------

  List<MeditationHistory> history = [];

  bool isLoading = true;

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
    });

    try {
      history = await _service.getHistory();
    } catch (e) {
      debugPrint(e.toString());

      history = [];
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  //----------------------------------------------------------
  // Session Name
  //----------------------------------------------------------

  String getSessionName(int type) {
    switch (type) {
      case 1:
        return "Quick Calm";

      case 2:
        return "Stress Relief";

      case 3:
        return "Deep Focus";

      case 4:
        return "Better Sleep";

      case 5:
        return "Mindfulness";

      case 6:
        return "Anxiety Relief";

      case 7:
        return "Breathing Exercise";

      case 8:
        return "Custom";

      default:
        return "Meditation";
    }
  }

  //----------------------------------------------------------
  // Icon
  //----------------------------------------------------------

  IconData getIcon(int type) {
    switch (type) {
      case 1:
        return Icons.self_improvement;

      case 2:
        return Icons.favorite;

      case 3:
        return Icons.psychology;

      case 4:
        return Icons.bedtime;

      case 5:
        return Icons.spa;

      case 6:
        return Icons.healing;

      case 7:
        return Icons.air;

      default:
        return Icons.self_improvement;
    }
  }
    //----------------------------------------------------------
  // Delete Session
  //----------------------------------------------------------

  Future<void> deleteSession(String id) async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Delete Session"),
        content: const Text(
          "Are you sure you want to delete this meditation session?",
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

    if (delete != true) return;

    final success = await _service.deleteMeditation(id);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Session deleted successfully."),
        ),
      );

      loadHistory();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to delete session."),
        ),
      );
    }
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> onRefresh() async {
    await loadHistory();
  }

  //----------------------------------------------------------
  // Date
  //----------------------------------------------------------

  String formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  //----------------------------------------------------------
  // Time
  //----------------------------------------------------------

  String formatTime(DateTime date) {
    final hour = date.hour > 12
        ? date.hour - 12
        : (date.hour == 0 ? 12 : date.hour);

    final minute =
        date.minute.toString().padLeft(2, '0');

    final period =
        date.hour >= 12 ? "PM" : "AM";

    return "$hour:$minute $period";
  }

  //----------------------------------------------------------
  // Duration
  //----------------------------------------------------------

  String durationText(int minutes) {
    if (minutes < 60) {
      return "$minutes min";
    }

    final h = minutes ~/ 60;
    final m = minutes % 60;

    return "${h}h ${m}m";
  }

  //----------------------------------------------------------
  // Status Color
  //----------------------------------------------------------

  Color statusColor(bool completed) {
    return completed
        ? Colors.green
        : Colors.orange;
  }

  //----------------------------------------------------------
  // Status Text
  //----------------------------------------------------------

  String statusText(bool completed) {
    return completed
        ? "Completed"
        : "In Progress";
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meditation History"),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : history.isEmpty
                ? ListView(
                    children: const [
                      SizedBox(height: 180),
                      Icon(
                        Icons.self_improvement,
                        size: 80,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 20),
                      Center(
                        child: Text(
                          "No Meditation History Found",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final item = history[index];

                      return Card(
                        elevation: 3,
                        margin:
                            const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding:
                              const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              //--------------------------------------------------
                              // Header
                              //--------------------------------------------------

                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor:
                                        Colors.teal
                                            .withOpacity(.15),
                                    child: Icon(
                                      getIcon(
                                          item.sessionType),
                                      color: Colors.teal,
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,
                                      children: [
                                        Text(
                                          item.customTitle ??
                                              getSessionName(
                                                  item.sessionType),
                                          style:
                                              const TextStyle(
                                            fontWeight:
                                                FontWeight
                                                    .bold,
                                            fontSize: 17,
                                          ),
                                        ),

                                        const SizedBox(
                                            height: 4),

                                        Text(
                                          "${formatDate(item.startedAt)} • ${formatTime(item.startedAt)}",
                                          style:
                                              const TextStyle(
                                            color:
                                                Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  IconButton(
                                    onPressed: () {
                                      deleteSession(
                                          item.id);
                                    },
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                  ),
                                ],
                              ),

                              const Divider(height: 25),

                              //--------------------------------------------------
                              // Duration
                              //--------------------------------------------------

                              Row(
                                children: [
                                  const Icon(
                                    Icons.timer,
                                    color: Colors.blue,
                                  ),

                                  const SizedBox(width: 10),

                                  const Text(
                                    "Duration",
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),

                                  const Spacer(),

                                  Text(
                                    durationText(item
                                        .durationMinutes),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              //--------------------------------------------------
                              // Calories
                              //--------------------------------------------------

                              Row(
                                children: [
                                  const Icon(
                                    Icons.local_fire_department,
                                    color: Colors.orange,
                                  ),

                                  const SizedBox(width: 10),

                                  const Text(
                                    "Calories",
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),

                                  const Spacer(),

                                  Text(
                                    "${item.caloriesBurned} kcal",
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              //--------------------------------------------------
                              // Status
                              //--------------------------------------------------

                              Row(
                                children: [
                                  Icon(
                                    item.isCompleted
                                        ? Icons.check_circle
                                        : Icons.schedule,
                                    color: statusColor(
                                        item.isCompleted),
                                  ),

                                  const SizedBox(width: 10),

                                  const Text(
                                    "Status",
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.w600,
                                    ),
                                  ),

                                  const Spacer(),

                                  Text(
                                    statusText(
                                        item.isCompleted),
                                    style: TextStyle(
                                      color: statusColor(
                                          item
                                              .isCompleted),
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              if (item.isBreathingExercise)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(
                                          top: 16),
                                  child: Row(
                                    children: const [
                                      Icon(
                                        Icons.air,
                                        color: Colors.teal,
                                      ),
                                      SizedBox(width: 10),
                                      Text(
                                        "Breathing Exercise",
                                        style: TextStyle(
                                          fontWeight:
                                              FontWeight
                                                  .bold,
                                          color:
                                              Colors.teal,
                                        ),
                                      ),
                                    ],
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