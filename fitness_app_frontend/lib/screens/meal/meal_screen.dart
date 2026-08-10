import 'package:fitness_app/models/meal/nutrition_summary.dart';
import 'package:fitness_app/models/meal/user_meal.dart';
import 'package:fitness_app/models/meal/meal_category.dart';
import 'package:flutter/material.dart';

import '../../services/meal_service.dart';
import 'meal_list_screen.dart';
import 'meal_goal_category_screen.dart';

class MealScreen extends StatefulWidget {
  const MealScreen({super.key});

  @override
  State<MealScreen> createState() => _MealScreenState();
}

class _MealScreenState extends State<MealScreen> {
  final MealService _mealService = MealService();

  NutritionSummary? summary;

  List<UserMeal> todayMeals = [];

  bool isLoading = true;

  bool hasError = false;

  // FIX: MealCategory isn't a const constructor, so this can't be
  // `static const` — changed to a plain static final list.
  // NOTE: adjust ids to match your actual backend/category table.
  static final List<MealCategory> _sectionCategories = [
    MealCategory(id: 1, name: "Breakfast", displayOrder: 1,isActive: true),
    MealCategory(id: 2, name: "Lunch", displayOrder: 2,isActive: true),
    MealCategory(id: 3, name: "Dinner", displayOrder: 3,isActive: true),
    MealCategory(id: 4, name: "Snacks", displayOrder: 4,isActive: true),
  ];

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadData();
  }

  //----------------------------------------------------------
  // Load Data
  //----------------------------------------------------------

  Future<void> loadData() async {
    try {
      setState(() {
        isLoading = true;
        hasError = false;
      });

      final summaryResponse =
          await _mealService.getNutritionSummary();

      final meals = await _mealService.getTodayMeals();

      if (!mounted) return;

      setState(() {
        summary = summaryResponse;

        todayMeals = meals;

        isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      setState(() {
        hasError = true;
        isLoading = false;
      });
    }
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refresh() async {
    await loadData();
  }

  //----------------------------------------------------------
  // Navigation: open the meal list for a given category, and
  // refresh the summary/today's meals if a meal was actually added.
  //----------------------------------------------------------

  Future<void> _openMealList(MealCategory category) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealListScreen(category: category),
      ),
    );

    if (result == true && mounted) {
      await loadData();
    }
  }

  //----------------------------------------------------------
  // FIX: FAB now opens the goal tabs -> category list screen
  // instead of doing nothing.
  //----------------------------------------------------------

  Future<void> _openAddMealFlow() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const MealGoalCategoryScreen(),
      ),
    );

    if (result == true && mounted) {
      await loadData();
    }
  }

  //----------------------------------------------------------
  // Build
  //----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        title: const Text("Meal & Nutrition"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              // FIX: no MealHistoryScreen exists yet in this project.
              // Left as a clearly-flagged stub rather than a silent no-op,
              // so tapping it gives real feedback instead of doing nothing.
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Meal history screen not implemented yet"),
                ),
              );
            },
          )
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddMealFlow,
        icon: const Icon(Icons.add),
        label: const Text("Add Meal"),
      ),
    );
  }

  //----------------------------------------------------------
  // Body
  //----------------------------------------------------------

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              "Unable to load meal data",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loadData,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNutritionSummary(),

            const SizedBox(height: 20),

            _buildMacroCards(),

            // FIX: this widget existed but was never added to the tree,
            // so Fat/Fiber never rendered.
            _buildExtraMacroCards(),

            const SizedBox(height: 25),

            const Text(
              "Today's Meals",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            _buildMealSection(_sectionCategories[0]),

            const SizedBox(height: 20),

            _buildMealSection(_sectionCategories[1]),

            const SizedBox(height: 20),

            _buildMealSection(_sectionCategories[2]),

            const SizedBox(height: 20),

            _buildMealSection(_sectionCategories[3]),

            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  //----------------------------------------------------------
  // Nutrition Summary
  //----------------------------------------------------------

  Widget _buildNutritionSummary() {
    if (summary == null) {
      return const SizedBox();
    }

    final progress =
        (summary!.caloriesProgress / 100).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Today's Calories",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),

          const SizedBox(height: 20),

          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 170,
                height: 170,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 12,
                  backgroundColor: Colors.grey.shade300,
                  color: Colors.green,
                ),
              ),

              Column(
                children: [
                  Text(
                    "${summary!.consumedCalories}",
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const Text(
                    "Consumed",
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            "${summary!.remainingCalories} kcal Remaining",
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            "Goal : ${summary!.goalCalories} kcal",
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  //----------------------------------------------------------
  // Macronutrients
  //----------------------------------------------------------

  Widget _buildMacroCards() {
    if (summary == null) {
      return const SizedBox();
    }

    return Row(
      children: [
        Expanded(
          child: _macroCard(
            "Protein",
            "${summary!.protein.toStringAsFixed(1)} g",
            Colors.red,
            Icons.fitness_center,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: _macroCard(
            "Carbs",
            "${summary!.carbs.toStringAsFixed(1)} g",
            Colors.orange,
            Icons.rice_bowl,
          ),
        ),
      ],
    );
  }

  Widget _macroCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withOpacity(.12),
            child: Icon(icon, color: color),
          ),

          const SizedBox(height: 12),

          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  //----------------------------------------------------------
  // Fat + Fiber Cards
  //----------------------------------------------------------

  Widget _buildExtraMacroCards() {
    if (summary == null) {
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          Expanded(
            child: _macroCard(
              "Fat",
              "${summary!.fat.toStringAsFixed(1)} g",
              Colors.purple,
              Icons.opacity,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: _macroCard(
              "Fiber",
              "${summary!.fiber.toStringAsFixed(1)} g",
              Colors.green,
              Icons.eco,
            ),
          ),
        ],
      ),
    );
  }

  //----------------------------------------------------------
  // Meal Section
  //----------------------------------------------------------

  Widget _buildMealSection(MealCategory category) {
    final meals = todayMeals
        .where(
          (e) =>
              e.mealCategory.toLowerCase() ==
              category.name.toLowerCase(),
        )
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //----------------------------------------
        // Section Header
        //----------------------------------------

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              category.name,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            TextButton.icon(
              // FIX: was a no-op TODO, now opens the meal list for
              // this category so the user can actually add something.
              onPressed: () => _openMealList(category),
              icon: const Icon(Icons.add),
              label: const Text("Add"),
            ),
          ],
        ),

        const SizedBox(height: 8),

        //----------------------------------------
        // Empty State
        //----------------------------------------

        if (meals.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.05),
                  blurRadius: 8,
                )
              ],
            ),
            child: const Center(
              child: Text(
                "No meal added",
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),
            ),
          )

        //----------------------------------------
        // Meal Cards
        //----------------------------------------

        else
          Column(
            children: meals
                .map((meal) => _mealCard(meal))
                .toList(),
          ),
      ],
    );
  }

  //----------------------------------------------------------
  // Meal Card
  //----------------------------------------------------------

  Widget _mealCard(UserMeal meal) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        children: [
          //--------------------------------------
          // Image
          //--------------------------------------

          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: meal.imageUrl != null &&
                    meal.imageUrl!.isNotEmpty
                ? Image.network(
                    meal.imageUrl!,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    // FIX: no errorBuilder before, a broken image URL
                    // would throw and could crash the render.
                    errorBuilder: (_, __, ___) => Container(
                      width: 70,
                      height: 70,
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.restaurant,
                        size: 35,
                      ),
                    ),
                  )
                : Container(
                    width: 70,
                    height: 70,
                    color: Colors.grey.shade200,
                    child: const Icon(
                      Icons.restaurant,
                      size: 35,
                    ),
                  ),
          ),

          const SizedBox(width: 15),

          //--------------------------------------
          // Details
          //--------------------------------------

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.mealName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  "${meal.caloriesConsumed} kcal",
                  style: const TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "Qty : ${meal.quantity}",
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  "${meal.mealTime.hour.toString().padLeft(2, '0')}:${meal.mealTime.minute.toString().padLeft(2, '0')}",
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          //--------------------------------------
          // Delete
          //--------------------------------------

          IconButton(
            icon: const Icon(
              Icons.delete_outline,
              color: Colors.red,
            ),
            onPressed: () => _deleteMeal(meal),
          ),
        ],
      ),
    );
  }

  //----------------------------------------------------------
  // Delete Meal
  // FIX: previously unguarded — any failure here (network error,
  // 404, etc.) would throw an uncaught exception. Now it fails
  // safely and tells the user what happened.
  //----------------------------------------------------------

  Future<void> _deleteMeal(UserMeal meal) async {
    try {
      await _mealService.deleteMeal(meal.id);

      if (!mounted) return;

      await loadData();
    } catch (e) {
      debugPrint(e.toString());

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not delete meal. Please try again."),
        ),
      );
    }
  }
}