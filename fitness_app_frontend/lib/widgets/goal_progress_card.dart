import 'package:flutter/material.dart';

class GoalProgressCard extends StatelessWidget {
  final String title;
  final String unit;
  final IconData icon;

  final double progress;

  final double current;
  final double goal;

  final Color color;

  const GoalProgressCard({
    super.key,
    required this.title,
    required this.unit,
    required this.icon,
    required this.progress,
    required this.current,
    required this.goal,
    this.color = Colors.green,
  });

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0, 100);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 8,
      ),
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            //--------------------------------------------------
            // Header
            //--------------------------------------------------

            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: color.withOpacity(.15),
                  child: Icon(
                    icon,
                    color: color,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                ),

                Text(
                  "${value.toStringAsFixed(0)}%",
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            //--------------------------------------------------
            // Progress Bar
            //--------------------------------------------------

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: value / 100,
                minHeight: 10,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),

            const SizedBox(height: 14),

            //--------------------------------------------------
            // Current / Goal
            //--------------------------------------------------

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${current.toStringAsFixed(0)} $unit",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "${goal.toStringAsFixed(0)} $unit",
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}