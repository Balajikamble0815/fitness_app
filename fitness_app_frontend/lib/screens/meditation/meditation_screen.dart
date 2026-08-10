import 'package:flutter/material.dart';

import '../../models/meditation/meditation.dart';
import '../../models/meditation/meditation_stats.dart';
import '../../services/meditation_service.dart';
import '../../widgets/meditation_card.dart';
import '../../widgets/stats_card.dart';
import 'breathing_screen.dart';
import 'meditation_history_screen.dart';
import 'meditation_timer_screen.dart';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({super.key});

  @override
  State<MeditationScreen> createState() =>
      _MeditationScreenState();
}

class _MeditationScreenState
    extends State<MeditationScreen> {
  //----------------------------------------------------------
  // Service
  //----------------------------------------------------------

  final MeditationService _service =
      MeditationService();

  //----------------------------------------------------------
  // Data
  //----------------------------------------------------------

  Meditation? todayMeditation;

  MeditationStats? statistics;

  bool isLoading = true;

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadData();
  }

  //----------------------------------------------------------
  // Load Screen Data
  //----------------------------------------------------------

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    try {
      todayMeditation =
          await _service.getTodayMeditation();

      statistics =
          await _service.getStatistics();
    } catch (e) {
      debugPrint(e.toString());
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refreshData() async {
    await loadData();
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
  // Open Meditation Timer
  //----------------------------------------------------------

  void openMeditationTimer({
    required int sessionType,
    required String title,
    required int minutes,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MeditationTimerScreen(
          sessionType: sessionType,
          title: title,
          durationMinutes: minutes,
        ),
      ),
    ).then((_) => loadData());
  }

  //----------------------------------------------------------
  // Open Breathing Exercise
  //----------------------------------------------------------

  void openBreathingExercise() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BreathingScreen(),
      ),
    ).then((_) => loadData());
  }

  //----------------------------------------------------------
  // Open History
  //----------------------------------------------------------

  void openHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MeditationHistoryScreen(),
      ),
    ).then((_) => loadData());
  }

  //----------------------------------------------------------
  // Quick Meditation Sessions
  //----------------------------------------------------------

  final List<Map<String, dynamic>> sessions = [
    {
      "type": 1,
      "title": "Quick Calm",
      "duration": 3,
      "icon": Icons.self_improvement,
      "color": Colors.teal,
    },
    {
      "type": 2,
      "title": "Stress Relief",
      "duration": 5,
      "icon": Icons.favorite,
      "color": Colors.red,
    },
    {
      "type": 3,
      "title": "Deep Focus",
      "duration": 10,
      "icon": Icons.psychology,
      "color": Colors.deepPurple,
    },
    {
      "type": 4,
      "title": "Better Sleep",
      "duration": 20,
      "icon": Icons.bedtime,
      "color": Colors.indigo,
    },
    {
      "type": 5,
      "title": "Mindfulness",
      "duration": 15,
      "icon": Icons.spa,
      "color": Colors.green,
    },
    {
      "type": 6,
      "title": "Anxiety Relief",
      "duration": 8,
      "icon": Icons.healing,
      "color": Colors.orange,
    },
  ];

  //----------------------------------------------------------
  // Open Session
  //----------------------------------------------------------

  void openSession(Map<String, dynamic> session) {
    openMeditationTimer(
      sessionType: session["type"],
      title: session["title"],
      minutes: session["duration"],
    );
  }
    @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Meditation"),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: openHistory,
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: refreshData,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  //--------------------------------------------------
                  // Today's Statistics
                  //--------------------------------------------------

                  const Text(
                    "Today's Statistics",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: "Minutes",
                          value:
                              "${statistics?.todayMinutes ?? 0}",
                          icon: Icons.timer,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          title: "Sessions",
                          value:
                              "${statistics?.todaySessions ?? 0}",
                          icon: Icons.self_improvement,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: StatsCard(
                          title: "Streak",
                          value:
                              "${statistics?.currentStreak ?? 0} Days",
                          icon:
                              Icons.local_fire_department,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: StatsCard(
                          title: "Completion",
                          value:
                              "${statistics?.completionRate.toStringAsFixed(0) ?? "0"}%",
                          icon: Icons.check_circle,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  //--------------------------------------------------
                  // Today's Meditation
                  //--------------------------------------------------

                  if (todayMeditation != null)
                    Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding:
                            const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Today's Meditation",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 15),

                            Row(
                              children: [
                                const Icon(
                                  Icons.self_improvement,
                                  color: Colors.teal,
                                ),

                                const SizedBox(width: 10),

                                Expanded(
                                  child: Text(
                                    todayMeditation!
                                            .customTitle ??
                                        getSessionName(
                                          todayMeditation!
                                              .sessionType,
                                        ),
                                    style:
                                        const TextStyle(
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 10),

                            Text(
                              "Duration : ${todayMeditation!.durationMinutes} Minutes",
                            ),

                            const SizedBox(height: 5),

                            Text(
                              "Calories : ${todayMeditation!.caloriesBurned}",
                            ),

                            const SizedBox(height: 5),

                            Text(
                              todayMeditation!
                                      .isCompleted
                                  ? "Completed"
                                  : "In Progress",
                              style: TextStyle(
                                color: todayMeditation!
                                        .isCompleted
                                    ? Colors.green
                                    : Colors.orange,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 30),

                  //--------------------------------------------------
                  // Quick Sessions
                  //--------------------------------------------------

                  const Text(
                    "Quick Meditation",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  ...sessions.map(
                    (session) => MeditationCard(
                      title: session["title"],
                      duration:
                          "${session["duration"]} Minutes",
                      icon: session["icon"],
                      color: session["color"],
                      onTap: () =>
                          openSession(session),
                    ),
                  ),
                                    const SizedBox(height: 30),

                  //--------------------------------------------------
                  // Breathing Exercise
                  //--------------------------------------------------

                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFE0F2F1),
                        child: Icon(
                          Icons.air,
                          color: Colors.teal,
                        ),
                      ),
                      title: const Text(
                        "Breathing Exercise",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        "Guided inhale • hold • exhale",
                      ),
                      trailing: const Icon(
                        Icons.arrow_forward_ios,
                        size: 18,
                      ),
                      onTap: openBreathingExercise,
                    ),
                  ),

                  const SizedBox(height: 20),

                  //--------------------------------------------------
                  // History Button
                  //--------------------------------------------------

                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: openHistory,
                      icon: const Icon(Icons.history),
                      label: const Text(
                        "View Meditation History",
                      ),
                    ),
                  ),

                  const SizedBox(height: 100),
                ],
              ),
      ),

      //--------------------------------------------------
      // Floating Action Button
      //--------------------------------------------------

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          openMeditationTimer(
            sessionType: 1,
            title: "Quick Calm",
            minutes: 5,
          );
        },
        icon: const Icon(Icons.play_arrow),
        label: const Text("Start"),
      ),
    );
  }
}