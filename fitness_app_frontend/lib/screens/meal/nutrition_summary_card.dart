import 'package:fitness_app/models/meal/nutrition_summary.dart';
import 'package:flutter/material.dart';


class NutritionSummaryCard extends StatelessWidget {
  final NutritionSummary summary;

  const NutritionSummaryCard({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final progress =
        summary.goalCalories == 0
            ? 0.0
            : (summary.consumedCalories /
                    summary.goalCalories)
                .clamp(0.0, 1.0);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            //--------------------------------------------------
            // Title
            //--------------------------------------------------

            const Text(
              "Today's Nutrition",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            //--------------------------------------------------
            // Calories Circle
            //--------------------------------------------------

            SizedBox(
              height: 170,
              width: 170,
              child: Stack(
                alignment: Alignment.center,
                children: [

                  SizedBox(
                    width: 170,
                    height: 170,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      backgroundColor:
                          Colors.grey.shade300,
                      valueColor:
                          const AlwaysStoppedAnimation(
                        Colors.green,
                      ),
                    ),
                  ),

                  Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,
                    children: [

                      Text(
                        "${summary.consumedCalories}",
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),

                      const Text(
                        "Consumed",
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            //--------------------------------------------------
            // Goal / Remaining
            //--------------------------------------------------

            Row(
              children: [

                Expanded(
                  child: _statCard(
                    title: "Goal",
                    value:
                        "${summary.goalCalories}",
                    color: Colors.blue,
                    icon: Icons.flag,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _statCard(
                    title: "Remaining",
                    value:
                        "${summary.remainingCalories}",
                    color: Colors.orange,
                    icon: Icons.local_fire_department,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            //--------------------------------------------------
            // Macronutrients
            //--------------------------------------------------

            Row(
              children: [

                Expanded(
                  child: _macro(
                    "Protein",
                    summary.protein,
                    Colors.red,
                  ),
                ),

                Expanded(
                  child: _macro(
                    "Carbs",
                    summary.carbs,
                    Colors.blue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [

                Expanded(
                  child: _macro(
                    "Fat",
                    summary.fat,
                    Colors.purple,
                  ),
                ),

                Expanded(
                  child: _macro(
                    "Fiber",
                    summary.fiber,
                    Colors.green,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            //--------------------------------------------------
            // Meal Count
            //--------------------------------------------------

            const Divider(),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceAround,
              children: [

                _mealCount(
                  "Breakfast",
                  summary.breakfastCount,
                  Icons.breakfast_dining,
                ),

                _mealCount(
                  "Lunch",
                  summary.lunchCount,
                  Icons.lunch_dining,
                ),

                _mealCount(
                  "Dinner",
                  summary.dinnerCount,
                  Icons.dinner_dining,
                ),

                _mealCount(
                  "Snacks",
                  summary.snacksCount,
                  Icons.fastfood,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  //----------------------------------------------------------
  // Stat Card
  //----------------------------------------------------------

  Widget _statCard({
    required String title,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius:
            BorderRadius.circular(15),
      ),
      child: Column(
        children: [

          CircleAvatar(
            radius: 18,
            backgroundColor:
                color.withOpacity(.15),
            child: Icon(
              icon,
              color: color,
              size: 18,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  //----------------------------------------------------------
  // Macro Card
  //----------------------------------------------------------

  Widget _macro(
    String title,
    double value,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(.08),
        borderRadius:
            BorderRadius.circular(15),
      ),
      child: Column(
        children: [

          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            "${value.toStringAsFixed(1)} g",
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }

  //----------------------------------------------------------
  // Meal Count
  //----------------------------------------------------------

  Widget _mealCount(
    String title,
    int count,
    IconData icon,
  ) {
    return Column(
      children: [

        CircleAvatar(
          radius: 22,
          backgroundColor:
              Colors.green.shade100,
          child: Icon(
            icon,
            color: Colors.green,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          count.toString(),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),

        Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}