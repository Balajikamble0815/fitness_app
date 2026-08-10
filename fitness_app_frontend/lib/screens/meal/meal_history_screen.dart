import 'package:fitness_app/models/meal/user_meal.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/meal_service.dart';

class MealHistoryScreen extends StatefulWidget {
  const MealHistoryScreen({super.key});

  @override
  State<MealHistoryScreen> createState() =>
      _MealHistoryScreenState();
}

class _MealHistoryScreenState
    extends State<MealHistoryScreen> {
  final MealService _mealService = MealService();

  List<UserMeal> meals = [];
  List<UserMeal> filteredMeals = [];

  bool isLoading = true;
  bool hasError = false;

  String search = "";

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      setState(() {
        isLoading = true;
        hasError = false;
      });

      meals = await _mealService.getMealHistory();

      filteredMeals = meals;

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  Future<void> refresh() async {
    await loadHistory();
  }

  void filterMeals(String value) {
    setState(() {
      search = value;

      filteredMeals = meals.where((meal) {
        return meal.mealName
                .toLowerCase()
                .contains(value.toLowerCase()) ||
            meal.mealCategory
                .toLowerCase()
                .contains(value.toLowerCase()) ||
            meal.goalCategory
                .toLowerCase()
                .contains(value.toLowerCase());
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        title: const Text("Meal History"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (hasError) {
      return Center(
        child: ElevatedButton(
          onPressed: loadHistory,
          child: const Text("Retry"),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: SingleChildScrollView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSearch(),
            const SizedBox(height: 20),
            _buildHistory(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      decoration: InputDecoration(
        hintText: "Search meals...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
      onChanged: filterMeals,
    );
  }

  Widget _buildHistory() {
    if (filteredMeals.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: const [
            Icon(
              Icons.restaurant_menu,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Text(
              "No meal history found",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    Map<String, List<UserMeal>> groupedMeals = {};

    for (var meal in filteredMeals) {
      final key = DateFormat(
        "dd MMM yyyy",
      ).format(meal.mealTime);

      groupedMeals.putIfAbsent(key, () => []);

      groupedMeals[key]!.add(meal);
    }

    return Column(
      children: groupedMeals.entries.map((entry) {
        return Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Padding(
              padding:
                  const EdgeInsets.symmetric(
                vertical: 10,
              ),
              child: Text(
                _displayDate(entry.value.first.mealTime),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...entry.value.map(
              (meal) => _buildMealCard(meal),
            ),
            const SizedBox(height: 15),
          ],
        );
      }).toList(),
    );
  }

  String _displayDate(DateTime date) {
    final today = DateTime.now();

    final yesterday =
        today.subtract(const Duration(days: 1));

    if (date.year == today.year &&
        date.month == today.month &&
        date.day == today.day) {
      return "Today";
    }

    if (date.year == yesterday.year &&
        date.month == yesterday.month &&
        date.day == yesterday.day) {
      return "Yesterday";
    }

    return DateFormat("dd MMM yyyy").format(date);
  }

  Widget _buildMealCard(UserMeal meal) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: meal.imageUrl != null &&
                      meal.imageUrl!.isNotEmpty
                  ? Image.network(
                      meal.imageUrl!,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _placeholderImage(),
                    )
                  : _placeholderImage(),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.mealName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.restaurant,
                        size: 16,
                        color: Colors.green,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        meal.mealCategory,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.flag,
                        size: 16,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        meal.goalCategory,
                        style: const TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _chip(
                        Icons.local_fire_department,
                        "${meal.caloriesConsumed} kcal",
                        Colors.orange,
                      ),
                      _chip(
                        Icons.fitness_center,
                        "${meal.protein.toStringAsFixed(1)} g",
                        Colors.red,
                      ),
                      _chip(
                        Icons.rice_bowl,
                        "${meal.carbs.toStringAsFixed(1)} g",
                        Colors.blue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat(
                      "hh:mm a",
                    ).format(meal.mealTime),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
              onPressed: () {
                _deleteMeal(meal);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteMeal(UserMeal meal) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete Meal"),
          content: Text(
            "Delete '${meal.mealName}' from history?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    try {
      await _mealService.deleteMeal(meal.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Meal deleted."),
        ),
      );

      await loadHistory();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Widget _chip(
    IconData icon,
    String text,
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
            text,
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

  Widget _placeholderImage() {
    return Container(
      width: 80,
      height: 80,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.restaurant,
        size: 35,
        color: Colors.grey,
      ),
    );
  }
}