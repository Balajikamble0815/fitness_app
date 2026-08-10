import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/breathing_circle.dart';

class BreathingScreen extends StatefulWidget {
  const BreathingScreen({super.key});

  @override
  State<BreathingScreen> createState() =>
      _BreathingScreenState();
}

class _BreathingScreenState
    extends State<BreathingScreen> {
  //----------------------------------------------------------
  // Timer
  //----------------------------------------------------------

  Timer? _timer;

  //----------------------------------------------------------
  // Breathing Cycle
  //----------------------------------------------------------

  String _phase = "Inhale";

  int _secondsLeft = 4;

  bool _isRunning = false;

  //----------------------------------------------------------
  // Pattern
  //----------------------------------------------------------

  // Inhale -> Hold -> Exhale

  final List<Map<String, dynamic>> _pattern = [
    {
      "phase": "Inhale",
      "seconds": 4,
    },
    {
      "phase": "Hold",
      "seconds": 4,
    },
    {
      "phase": "Exhale",
      "seconds": 6,
    },
  ];

  int _currentIndex = 0;

  //----------------------------------------------------------
  // Statistics
  //----------------------------------------------------------

  int _completedCycles = 0;

  int _totalSeconds = 0;

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    _loadCurrentPhase();
  }

  //----------------------------------------------------------
  // Load Current Phase
  //----------------------------------------------------------

  void _loadCurrentPhase() {
    _phase = _pattern[_currentIndex]["phase"];

    _secondsLeft =
        _pattern[_currentIndex]["seconds"];
  }

  //----------------------------------------------------------
  // Dispose
  //----------------------------------------------------------

  @override
  void dispose() {
    _timer?.cancel();

    super.dispose();
  }
  //----------------------------------------------------------
  // Start Breathing
  //----------------------------------------------------------

  void _startBreathing() {
    if (_isRunning) return;

    _isRunning = true;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted) return;

        setState(() {
          _secondsLeft--;
          _totalSeconds++;
        });

        if (_secondsLeft <= 0) {
          _nextPhase();
        }
      },
    );

    setState(() {});
  }

  //----------------------------------------------------------
  // Next Phase
  //----------------------------------------------------------

  void _nextPhase() {
    _currentIndex++;

    if (_currentIndex >= _pattern.length) {
      _currentIndex = 0;
      _completedCycles++;
    }

    _loadCurrentPhase();

    setState(() {});
  }

  //----------------------------------------------------------
  // Pause
  //----------------------------------------------------------

  void _pauseBreathing() {
    _timer?.cancel();

    _isRunning = false;

    setState(() {});
  }

  //----------------------------------------------------------
  // Reset
  //----------------------------------------------------------

  void _resetBreathing() {
    _timer?.cancel();

    _isRunning = false;

    _currentIndex = 0;

    _completedCycles = 0;

    _totalSeconds = 0;

    _loadCurrentPhase();

    setState(() {});
  }

  //----------------------------------------------------------
  // Stop Session
  //----------------------------------------------------------

  void _stopSession() {
    _timer?.cancel();

    _isRunning = false;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Session Completed"),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.self_improvement,
              size: 70,
              color: Colors.teal,
            ),

            const SizedBox(height: 20),

            Text(
              "Completed Cycles : $_completedCycles",
            ),

            const SizedBox(height: 8),

            Text(
              "Duration : ${_totalSeconds ~/ 60} min ${_totalSeconds % 60} sec",
            ),
          ],
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("OK"),
          ),
        ],
      ),
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Breathing Exercise"),
        centerTitle: true,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),

              //--------------------------------------------------
              // Breathing Circle
              //--------------------------------------------------

              Expanded(
                child: Center(
                  child: BreathingCircle(
                    phase: _phase,
                    seconds: _secondsLeft,
                  ),
                ),
              ),

              //--------------------------------------------------
              // Statistics
              //--------------------------------------------------

              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.repeat,
                            color: Colors.teal,
                          ),

                          const SizedBox(width: 10),

                          const Text(
                            "Completed Cycles",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Spacer(),

                          Text(
                            "$_completedCycles",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [
                          const Icon(
                            Icons.timer,
                            color: Colors.orange,
                          ),

                          const SizedBox(width: 10),

                          const Text(
                            "Duration",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const Spacer(),

                          Text(
                            "${_totalSeconds ~/ 60}m ${_totalSeconds % 60}s",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              //--------------------------------------------------
              // Controls
              //--------------------------------------------------

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed:
                        _isRunning ? null : _startBreathing,
                    icon: const Icon(Icons.play_arrow),
                    label: const Text("Start"),
                  ),

                  ElevatedButton.icon(
                    onPressed:
                        _isRunning ? _pauseBreathing : null,
                    icon: const Icon(Icons.pause),
                    label: const Text("Pause"),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _resetBreathing,
                    icon: const Icon(Icons.refresh),
                    label: const Text("Reset"),
                  ),

                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _stopSession,
                    icon: const Icon(Icons.stop),
                    label: const Text("Stop"),
                  ),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}