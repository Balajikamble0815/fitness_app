import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/meditation/meditation.dart';
import '../../services/meditation_service.dart';

class MeditationTimerScreen extends StatefulWidget {
  final int sessionType;
  final String title;
  final int durationMinutes;

  const MeditationTimerScreen({
    super.key,
    required this.sessionType,
    required this.title,
    required this.durationMinutes,
  });

  @override
  State<MeditationTimerScreen> createState() =>
      _MeditationTimerScreenState();
}

class _MeditationTimerScreenState
    extends State<MeditationTimerScreen> {
  //----------------------------------------------------------
  // Service
  //----------------------------------------------------------

  final MeditationService _service = MeditationService();

  //----------------------------------------------------------
  // Timer
  //----------------------------------------------------------

  Timer? _timer;

  late int totalSeconds;

  late int remainingSeconds;

  bool isRunning = false;

  bool isPaused = false;

  //----------------------------------------------------------
  // Session
  //----------------------------------------------------------

  Meditation? meditationSession;

  bool isLoading = false;

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    totalSeconds = widget.durationMinutes * 60;

    remainingSeconds = totalSeconds;
  }

  //----------------------------------------------------------
  // Time
  //----------------------------------------------------------

  String get formattedTime {
    final minutes = (remainingSeconds ~/ 60)
        .toString()
        .padLeft(2, "0");

    final seconds = (remainingSeconds % 60)
        .toString()
        .padLeft(2, "0");

    return "$minutes:$seconds";
  }

  //----------------------------------------------------------
  // Progress
  //----------------------------------------------------------

  double get progress =>
      remainingSeconds / totalSeconds;

  //----------------------------------------------------------
  // Dispose
  //----------------------------------------------------------

  @override
  void dispose() {
    _timer?.cancel();

    super.dispose();
  }
    //----------------------------------------------------------
  // Start Meditation API
  //----------------------------------------------------------

  Future<void> startMeditation() async {
    if (meditationSession != null) {
      _startTimer();
      return;
    }

    setState(() {
      isLoading = true;
    });

    final result = await _service.startMeditation(
      sessionType: widget.sessionType,
      durationMinutes: widget.durationMinutes,
      customTitle: widget.title,
      isBreathingExercise: false,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to start meditation."),
        ),
      );
      return;
    }

    meditationSession = result;

    _startTimer();
  }

  //----------------------------------------------------------
  // Start Timer
  //----------------------------------------------------------

  void _startTimer() {
    if (isRunning) return;

    isRunning = true;
    isPaused = false;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) return;

        if (remainingSeconds <= 0) {
          timer.cancel();

          isRunning = false;

          finishMeditation();

          return;
        }

        setState(() {
          remainingSeconds--;
        });
      },
    );

    setState(() {});
  }

  //----------------------------------------------------------
  // Pause Timer
  //----------------------------------------------------------

  void pauseTimer() {
    _timer?.cancel();

    isRunning = false;
    isPaused = true;

    setState(() {});
  }

  //----------------------------------------------------------
  // Resume Timer
  //----------------------------------------------------------

  void resumeTimer() {
    if (!isPaused) return;

    _startTimer();
  }

  //----------------------------------------------------------
  // Reset Timer
  //----------------------------------------------------------

  void resetTimer() {
    _timer?.cancel();

    remainingSeconds = totalSeconds;

    isRunning = false;
    isPaused = false;

    setState(() {});
  }
    //----------------------------------------------------------
  // Finish Meditation
  //----------------------------------------------------------

  Future<void> finishMeditation() async {
    if (meditationSession == null) return;

    setState(() {
      isLoading = true;
    });

    final completedMinutes =
        ((totalSeconds - remainingSeconds) / 60).ceil();

    // Simple estimation: 2 calories per minute
    final calories = completedMinutes * 2;

    final result = await _service.finishMeditation(
      sessionId: meditationSession!.id,
      durationMinutes: completedMinutes,
      caloriesBurned: calories,
      isCompleted: true,
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
      isRunning = false;
      isPaused = false;
    });

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Unable to finish meditation."),
        ),
      );
      return;
    }

    _showCompletedDialog(
      completedMinutes,
      calories,
    );
  }

  //----------------------------------------------------------
  // Stop Session
  //----------------------------------------------------------

  Future<void> stopSession() async {
    _timer?.cancel();

    await finishMeditation();
  }

  //----------------------------------------------------------
  // Completion Dialog
  //----------------------------------------------------------

  void _showCompletedDialog(
    int minutes,
    int calories,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Center(
            child: Text("Great Job! 🎉"),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.self_improvement,
                color: Colors.teal,
                size: 80,
              ),

              const SizedBox(height: 20),

              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "$minutes Minutes Completed",
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                "$calories Calories Burned",
                style: const TextStyle(
                  fontSize: 16,
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Dialog

                  Navigator.pop(context, true); // Screen
                },
                child: const Text("Done"),
              ),
            ),
          ],
        );
      },
    );
  }

  //----------------------------------------------------------
  // Exit Confirmation
  //----------------------------------------------------------

  Future<bool> confirmExit() async {
    if (!isRunning) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Exit Meditation"),
        content: const Text(
          "Your meditation session is still running.\n\nDo you really want to leave?",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            child: const Text("No"),
          ),
          ElevatedButton(
            onPressed: () {
              _timer?.cancel();

              Navigator.pop(context, true);
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );

    return result ?? false;
  }
    @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !isRunning,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final exit = await confirmExit();

        if (exit && mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  //--------------------------------------------------
                  // Session Title
                  //--------------------------------------------------

                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "${widget.durationMinutes} Minutes Meditation",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 40),

                  //--------------------------------------------------
                  // Progress
                  //--------------------------------------------------

                  Center(
                    child: SizedBox(
                      width: 260,
                      height: 260,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 260,
                            height: 260,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 12,
                              backgroundColor:
                                  Colors.grey.shade300,
                              valueColor:
                                  const AlwaysStoppedAnimation(
                                Colors.teal,
                              ),
                            ),
                          ),

                          Column(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.self_improvement,
                                size: 55,
                                color: Colors.teal,
                              ),

                              const SizedBox(height: 16),

                              Text(
                                formattedTime,
                                style: const TextStyle(
                                  fontSize: 40,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  //--------------------------------------------------
                  // Controls
                  //--------------------------------------------------

                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      if (!isRunning &&
                          !isPaused &&
                          meditationSession == null)
                        ElevatedButton.icon(
                          onPressed: startMeditation,
                          icon:
                              const Icon(Icons.play_arrow),
                          label: const Text("Start"),
                        ),

                      if (isRunning)
                        ElevatedButton.icon(
                          onPressed: pauseTimer,
                          icon: const Icon(Icons.pause),
                          label: const Text("Pause"),
                        ),

                      if (isPaused)
                        ElevatedButton.icon(
                          onPressed: resumeTimer,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text("Resume"),
                        ),

                      ElevatedButton.icon(
                        onPressed: resetTimer,
                        icon: const Icon(Icons.refresh),
                        label: const Text("Reset"),
                      ),

                      if (meditationSession != null)
                        ElevatedButton.icon(
                          style:
                              ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: stopSession,
                          icon: const Icon(Icons.stop),
                          label: const Text("Finish"),
                        ),
                    ],
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),

            //--------------------------------------------------
            // Loading
            //--------------------------------------------------

            if (isLoading)
              Container(
                color: Colors.black26,
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
          ],
        ),
      ),
    );
  }

}
