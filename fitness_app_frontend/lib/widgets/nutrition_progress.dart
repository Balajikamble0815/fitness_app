import 'package:flutter/material.dart';

class NutritionProgress extends StatelessWidget {
  final String title;
  final double current;
  final double goal;
  final Color color;
  final IconData icon;
  final String unit;

  const NutritionProgress({
    super.key,
    required this.title,
    required this.current,
    required this.goal,
    required this.color,
    required this.icon,
    this.unit = "g",
  });

  @override
  Widget build(BuildContext context) {
    final double progress =
        goal == 0 ? 0 : (current / goal).clamp(0.0, 1.0);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [

            //--------------------------------------------------
            // Icon
            //--------------------------------------------------

            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(.15),
              child: Icon(
                icon,
                color: color,
              ),
            ),

            const SizedBox(width: 16),

            //--------------------------------------------------
            // Details
            //--------------------------------------------------

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    "${current.toStringAsFixed(1)} / ${goal.toStringAsFixed(1)} $unit",
                    style: TextStyle(
                      color: Colors.grey.shade700,
                    ),
                  ),

                  const SizedBox(height: 10),

                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor:
                          Colors.grey.shade300,
                      valueColor:
                          AlwaysStoppedAnimation(color),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            //--------------------------------------------------
            // Percentage
            //--------------------------------------------------

            Text(
              "${(progress * 100).round()}%",
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}