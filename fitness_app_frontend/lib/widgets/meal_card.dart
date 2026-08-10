import 'package:flutter/material.dart';

import '../models/meal/meal.dart';

class MealCard extends StatelessWidget {
  final Meal meal;
  final VoidCallback? onTap;

  const MealCard({
    super.key,
    required this.meal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [

              //------------------------------------------------------
              // Image
              //------------------------------------------------------

              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: meal.imageUrl != null &&
                        meal.imageUrl!.isNotEmpty
                    ? Image.network(
                        meal.imageUrl!,
                        width: 95,
                        height: 95,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _placeholderImage(),
                      )
                    : _placeholderImage(),
              ),

              const SizedBox(width: 14),

              //------------------------------------------------------
              // Details
              //------------------------------------------------------

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      meal.description ?? "",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [

                        _infoChip(
                          Icons.local_fire_department,
                          "${meal.calories}",
                          Colors.orange,
                        ),

                        const SizedBox(width: 6),

                        _infoChip(
                          Icons.fitness_center,
                          "${meal.protein}g",
                          Colors.red,
                        ),

                        const SizedBox(width: 6),

                        _infoChip(
                          Icons.rice_bowl,
                          "${meal.carbs}g",
                          Colors.blue,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [

                        Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: meal.isVegetarian
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            borderRadius:
                                BorderRadius.circular(30),
                          ),
                          child: Text(
                            meal.isVegetarian
                                ? "Veg"
                                : "Non-Veg",
                            style: TextStyle(
                              color: meal.isVegetarian
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight:
                                  FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),

                        const Spacer(),

                        Icon(
                          Icons.schedule,
                          color: Colors.grey.shade600,
                          size: 18,
                        ),

                        const SizedBox(width: 4),

                        Text(
                          "${meal.preparationTime} min",
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              //------------------------------------------------------
              // Arrow
              //------------------------------------------------------

              const Icon(
                Icons.arrow_forward_ios,
                size: 18,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  //------------------------------------------------------
  // Nutrition Chip
  //------------------------------------------------------

  Widget _infoChip(
    IconData icon,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [

          Icon(
            icon,
            size: 14,
            color: color,
          ),

          const SizedBox(width: 4),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  //------------------------------------------------------
  // Placeholder
  //------------------------------------------------------

  Widget _placeholderImage() {
    return Container(
      width: 95,
      height: 95,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.restaurant,
        size: 38,
        color: Colors.grey,
      ),
    );
  }
}