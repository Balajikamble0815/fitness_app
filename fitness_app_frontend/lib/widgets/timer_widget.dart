import 'dart:async';

import 'package:flutter/material.dart';

class TimerWidget extends StatefulWidget {
  final int totalSeconds;

  final VoidCallback? onCompleted;

  final ValueChanged<int>? onTick;

  const TimerWidget({
    super.key,
    required this.totalSeconds,
    this.onCompleted,
    this.onTick,
  });

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<TimerWidget> {
  Timer? _timer;

  late int _remainingSeconds;

  bool _isRunning = false;

  @override
  void initState() {
    super.initState();

    _remainingSeconds = widget.totalSeconds;
  }

  //----------------------------------------------------------
  // Start
  //----------------------------------------------------------

  void _startTimer() {
    if (_isRunning) return;

    _isRunning = true;

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_remainingSeconds <= 0) {
          timer.cancel();

          _isRunning = false;

          widget.onCompleted?.call();

          return;
        }

        setState(() {
          _remainingSeconds--;
        });

        widget.onTick?.call(_remainingSeconds);
      },
    );

    setState(() {});
  }

  //----------------------------------------------------------
  // Pause
  //----------------------------------------------------------

  void _pauseTimer() {
    _timer?.cancel();

    _isRunning = false;

    setState(() {});
  }

  //----------------------------------------------------------
  // Reset
  //----------------------------------------------------------

  void _resetTimer() {
    _timer?.cancel();

    _remainingSeconds = widget.totalSeconds;

    _isRunning = false;

    setState(() {});
  }

  //----------------------------------------------------------
  // Time Format
  //----------------------------------------------------------

  String get formattedTime {
    final minutes = (_remainingSeconds ~/ 60)
        .toString()
        .padLeft(2, '0');

    final seconds = (_remainingSeconds % 60)
        .toString()
        .padLeft(2, '0');

    return "$minutes:$seconds";
  }

  //----------------------------------------------------------
  // Progress
  //----------------------------------------------------------

  double get progress =>
      _remainingSeconds / widget.totalSeconds;

  @override
  void dispose() {
    _timer?.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        //------------------------------------------------------
        // Progress
        //------------------------------------------------------

        SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  backgroundColor: Colors.grey.shade300,
                ),
              ),

              Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.self_improvement,
                    size: 40,
                    color: Colors.teal,
                  ),

                  const SizedBox(height: 12),

                  Text(
                    formattedTime,
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 35),

        //------------------------------------------------------
        // Buttons
        //------------------------------------------------------

        Row(
          mainAxisAlignment:
              MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              onPressed:
                  _isRunning ? null : _startTimer,
              icon: const Icon(Icons.play_arrow),
              label: const Text("Start"),
            ),

            ElevatedButton.icon(
              onPressed:
                  _isRunning ? _pauseTimer : null,
              icon: const Icon(Icons.pause),
              label: const Text("Pause"),
            ),

            ElevatedButton.icon(
              onPressed: _resetTimer,
              icon: const Icon(Icons.refresh),
              label: const Text("Reset"),
            ),
          ],
        ),
      ],
    );
  }
}