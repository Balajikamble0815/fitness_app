import 'package:flutter/material.dart';

import '../../models/meal/goal_category.dart';
import '../../models/meal/meal_category.dart';
import '../../services/meal_service.dart';
import 'meal_list_screen.dart';

// Flow: user taps a goal tab (Weight Gain / Maintain Weight / Weight Loss)
// -> sees the meal category list -> taps a category -> goes to
// MealListScreen, pre-filtered to that goal.
class MealGoalCategoryScreen extends StatefulWidget {
  const MealGoalCategoryScreen({super.key});

  @override
  State<MealGoalCategoryScreen> createState() =>
      _MealGoalCategoryScreenState();
}

class _MealGoalCategoryScreenState extends State<MealGoalCategoryScreen>
    with SingleTickerProviderStateMixin {
  final MealService _mealService = MealService();

  List<GoalCategory> goals = [];
  List<MealCategory> categories = [];

  TabController? _tabController;

  bool isLoading = true;
  bool hasError = false;

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadData();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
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
      final categoriesResponse = await _mealService.getMealCategories();

      if (!mounted) return;

      _tabController?.dispose();
      _tabController = TabController(
        length: goalsResponse.length,
        vsync: this,
      );

      setState(() {
        goals = goalsResponse;
        categories = categoriesResponse;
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
  // Label / Icon Helpers
  // NOTE: normalizes whatever the backend's GoalCategory.name is
  // into "Weight Gain" / "Maintain Weight" / "Weight Loss". If your
  // API already returns those exact strings, this is a no-op.
  //----------------------------------------------------------

  String _goalLabel(String rawName) {
    final normalized = rawName.toLowerCase().trim();

    if (normalized.contains("loss") || normalized.contains("cut")) {
      return "Weight Loss";
    }

    if (normalized.contains("gain") || normalized.contains("bulk")) {
      return "Weight Gain";
    }

    if (normalized.contains("maintain")) {
      return "Maintain Weight";
    }

    return rawName;
  }

  IconData _categoryIcon(String name) {
    final normalized = name.toLowerCase();

    if (normalized.contains("breakfast")) return Icons.free_breakfast;
    if (normalized.contains("lunch")) return Icons.lunch_dining;
    if (normalized.contains("dinner")) return Icons.dinner_dining;
    if (normalized.contains("snack")) return Icons.cookie;

    return Icons.restaurant_menu;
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
        title: const Text("Add Meal"),
        bottom: _tabController == null
            ? null
            : TabBar(
                controller: _tabController,
                isScrollable: goals.length > 3,
                labelColor: Colors.green.shade700,
                unselectedLabelColor: Colors.grey,
                indicatorColor: Colors.green,
                tabs: goals
                    .map((goal) => Tab(text: _goalLabel(goal.name)))
                    .toList(),
              ),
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

    if (hasError || _tabController == null) {
      return Center(
        child: ElevatedButton(
          onPressed: loadData,
          child: const Text("Retry"),
        ),
      );
    }

    if (goals.isEmpty) {
      return const Center(
        child: Text(
          "No goals available",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return TabBarView(
      controller: _tabController,
      children: goals.map((goal) => _buildCategoryList(goal)).toList(),
    );
  }

  //----------------------------------------------------------
  // Category List (per goal tab)
  //----------------------------------------------------------

  Widget _buildCategoryList(GoalCategory goal) {
    if (categories.isEmpty) {
      return const Center(
        child: Text(
          "No meal categories found",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];

        return _categoryCard(category, goal);
      },
    );
  }

  Widget _categoryCard(MealCategory category, GoalCategory goal) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MealListScreen(
              category: category,
              initialGoalId: goal.id,
            ),
          ),
        );

        if (result == true && mounted) {
          Navigator.pop(context, true);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Colors.green.shade50,
              child: Icon(
                _categoryIcon(category.name),
                color: Colors.green,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Text(
                category.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}