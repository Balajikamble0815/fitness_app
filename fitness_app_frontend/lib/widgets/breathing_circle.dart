import 'package:flutter/material.dart';

class BreathingCircle extends StatefulWidget {
  final String phase;
  final int seconds;

  const BreathingCircle({
    super.key,
    required this.phase,
    required this.seconds,
  });

  @override
  State<BreathingCircle> createState() => _BreathingCircleState();
}

class _BreathingCircleState extends State<BreathingCircle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _animation = Tween<double>(
      begin: 180,
      end: 260,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _updateAnimation();
  }

  @override
  void didUpdateWidget(covariant BreathingCircle oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.phase != widget.phase) {
      _updateAnimation();
    }
  }

  void _updateAnimation() {
    switch (widget.phase) {
      case "Inhale":
        _controller.forward();
        break;

      case "Exhale":
        _controller.reverse();
        break;

      case "Hold":
        _controller.stop();
        break;
    }
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  Color get phaseColor {
    switch (widget.phase) {
      case "Inhale":
        return Colors.green;

      case "Hold":
        return Colors.orange;

      case "Exhale":
        return Colors.blue;

      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (_, __) {
        return Container(
          width: _animation.value,
          height: _animation.value,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: phaseColor.withOpacity(.15),
            border: Border.all(
              color: phaseColor,
              width: 5,
            ),
            boxShadow: [
              BoxShadow(
                color: phaseColor.withOpacity(.30),
                blurRadius: 25,
                spreadRadius: 8,
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Text(
                  widget.phase,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: phaseColor,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  "${widget.seconds}",
                  style: const TextStyle(
                    fontSize: 46,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}