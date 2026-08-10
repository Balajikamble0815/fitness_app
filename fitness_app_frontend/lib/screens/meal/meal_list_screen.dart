import 'package:flutter/material.dart';

import '../../models/meal/goal_category.dart';
import '../../models/meal/meal.dart';
import '../../models/meal/meal_category.dart';
import '../../services/meal_service.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final MealCategory category;

  // Optional: when the user got here by tapping a goal tab
  // (Weight Gain / Maintain Weight / Weight Loss), pre-select
  // that goal's filter chip.
  final int? initialGoalId;

  const MealListScreen({
    super.key,
    required this.category,
    this.initialGoalId,
  });

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealService _mealService = MealService();

  List<Meal> meals = [];
  List<Meal> filteredMeals = [];

  List<GoalCategory> goals = [];

  bool isLoading = true;
  bool hasError = false;

  int selectedGoal = 0;

  String search = "";

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    // Pre-select the goal filter if we arrived from a goal tab.
    selectedGoal = widget.initialGoalId ?? 0;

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

      final goalsResponse = await _mealService.getGoalCategories();

      final mealsResponse = await _mealService.getMealsByCategory(
        widget.category.id,
      );

      // FIX: async gap before setState — screen may have been popped
      // (e.g. user backed out quickly) by the time this resolves.
      if (!mounted) return;

      setState(() {
        goals = goalsResponse;
        meals = mealsResponse;
        isLoading = false;
      });

      // Apply the (possibly pre-selected) goal filter now that
      // meals/goals are loaded.
      filterMeals();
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
  // Filter Meals
  //----------------------------------------------------------

  void filterMeals() {
    setState(() {
      filteredMeals = meals.where((meal) {
        bool matchesGoal = selectedGoal == 0
            ? true
            : meal.goalCategoryId == selectedGoal;

        bool matchesSearch = meal.name
            .toLowerCase()
            .contains(search.toLowerCase());

        return matchesGoal && matchesSearch;
      }).toList();
    });
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refresh() async {
    await loadData();
  }

  //----------------------------------------------------------
  // Build
  //----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: Text(widget.category.name),
      ),
      body: _buildBody(),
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
        child: ElevatedButton(
          onPressed: loadData,
          child: const Text("Retry"),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSearch(),
            const SizedBox(height: 18),
            _buildGoalFilter(),
            const SizedBox(height: 20),
            _buildMealList(),
          ],
        ),
      ),
    );
  }

  //----------------------------------------------------------
  // Search
  //----------------------------------------------------------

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
      onChanged: (value) {
        search = value;
        filterMeals();
      },
    );
  }

  //----------------------------------------------------------
  // Goal Filter
  //----------------------------------------------------------

  Widget _buildGoalFilter() {
    return SizedBox(
      height: 45,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text("All"),
              selected: selectedGoal == 0,
              onSelected: (_) {
                setState(() {
                  selectedGoal = 0;
                });

                filterMeals();
              },
            ),
          ),
          ...goals.map(
            (goal) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(goal.name),
                selected: selectedGoal == goal.id,
                onSelected: (_) {
                  setState(() {
                    selectedGoal = goal.id;
                  });

                  filterMeals();
                },
              ),
            ),
          )
        ],
      ),
    );
  }

  //----------------------------------------------------------
  // Meal List
  //----------------------------------------------------------

  Widget _buildMealList() {
    if (filteredMeals.isEmpty) {
      // FIX: was Column(children: const [...]) with a Text using no
      // interpolation, which happened to work, but mixing `const` on
      // a list whose Icon/Text can vary is fragile. Made explicit
      // and non-const so future edits (e.g. dynamic empty message)
      // don't silently break.
      return Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            const Icon(
              Icons.restaurant_menu,
              size: 80,
              color: Colors.grey,
            ),
            const SizedBox(height: 15),
            Text(
              search.isEmpty
                  ? "No meals found"
                  : "No meals matching \"$search\"",
              style: const TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredMeals.length,
      itemBuilder: (context, index) {
        final meal = filteredMeals[index];

        return _mealCard(meal);
      },
    );
  }

  //----------------------------------------------------------
  // Meal Card
  //----------------------------------------------------------

  Widget _mealCard(Meal meal) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MealDetailScreen(
              mealId: meal.id,
            ),
          ),
        );

        if (result == true && mounted) {
          Navigator.pop(context, true);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            //--------------------------------------------------
            // Image
            //--------------------------------------------------

            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                bottomLeft: Radius.circular(18),
              ),
              child: meal.imageUrl != null &&
                      meal.imageUrl!.isNotEmpty
                  ? Image.network(
                      meal.imageUrl!,
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _imagePlaceholder(),
                    )
                  : _imagePlaceholder(),
            ),

            //--------------------------------------------------
            // Details
            //--------------------------------------------------

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    //--------------------------------------
                    // Name
                    //--------------------------------------

                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 6),

                    //--------------------------------------
                    // Description
                    //--------------------------------------

                    Text(
                      meal.description ?? "",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    //--------------------------------------
                    // Calories
                    //--------------------------------------

                    Row(
                      children: [
                        const Icon(
                          Icons.local_fire_department,
                          color: Colors.orange,
                          size: 18,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "${meal.calories} kcal",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    //--------------------------------------
                    // Nutrition Chips
                    //--------------------------------------

                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _nutritionChip(
                          Icons.fitness_center,
                          "${meal.protein}g Protein",
                          Colors.red,
                        ),
                        _nutritionChip(
                          Icons.rice_bowl,
                          "${meal.carbs}g Carbs",
                          Colors.orange,
                        ),
                        _nutritionChip(
                          Icons.opacity,
                          "${meal.fat}g Fat",
                          Colors.purple,
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    //--------------------------------------
                    // Bottom Row
                    //--------------------------------------

                    Row(
                      children: [
                        //--------------------------------
                        // Veg / Non Veg
                        //--------------------------------

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: meal.isVegetarian
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            meal.isVegetarian ? "Veg" : "Non-Veg",
                            style: TextStyle(
                              color: meal.isVegetarian
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const Spacer(),

                        //--------------------------------
                        // Prep Time
                        //--------------------------------

                        Row(
                          children: [
                            const Icon(
                              Icons.schedule,
                              size: 18,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              "${meal.preparationTime} min",
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            //--------------------------------------------------
            // Arrow
            //--------------------------------------------------

            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(
                Icons.arrow_forward_ios,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  //----------------------------------------------------------
  // Nutrition Chip
  //----------------------------------------------------------

  Widget _nutritionChip(
    IconData icon,
    String text,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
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
            size: 15,
            color: color,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  //----------------------------------------------------------
  // Image Placeholder
  //----------------------------------------------------------

  Widget _imagePlaceholder() {
    return Container(
      width: 120,
      height: 120,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.restaurant,
        size: 45,
        color: Colors.grey,
      ),
    );
  }
}