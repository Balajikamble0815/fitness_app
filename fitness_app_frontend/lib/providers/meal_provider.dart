import 'package:fitness_app/models/meal/nutrition_summary.dart';
import 'package:fitness_app/models/meal/user_meal.dart';
import 'package:flutter/material.dart';

import '../models/meal/goal_category.dart';
import '../models/meal/meal.dart';
import '../models/meal/meal_category.dart';
import '../models/meal/meal_detail.dart';
import '../services/meal_service.dart';

class MealProvider extends ChangeNotifier {
  final MealService _mealService = MealService();

  //----------------------------------------------------------
  // Loading & Error
  //----------------------------------------------------------

  bool _isLoading = false;
  bool _hasError = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get hasError => _hasError;
  String? get errorMessage => _errorMessage;

  //----------------------------------------------------------
  // Categories
  //----------------------------------------------------------

  List<MealCategory> _mealCategories = [];

  List<MealCategory> get mealCategories => _mealCategories;

  //----------------------------------------------------------
  // Goal Categories
  //----------------------------------------------------------

  List<GoalCategory> _goalCategories = [];

  List<GoalCategory> get goalCategories => _goalCategories;

  //----------------------------------------------------------
  // Meals
  //----------------------------------------------------------

  List<Meal> _meals = [];

  List<Meal> get meals => _meals;

  //----------------------------------------------------------
  // Selected Meal
  //----------------------------------------------------------

  MealDetail? _selectedMeal;

  MealDetail? get selectedMeal => _selectedMeal;

  //----------------------------------------------------------
  // Today's Meals
  //----------------------------------------------------------

  List<UserMeal> _todayMeals = [];

  List<UserMeal> get todayMeals => _todayMeals;

  //----------------------------------------------------------
  // Meal History
  //----------------------------------------------------------

  List<UserMeal> _mealHistory = [];

  List<UserMeal> get mealHistory => _mealHistory;

  //----------------------------------------------------------
  // Nutrition Summary
  //----------------------------------------------------------

  NutritionSummary? _nutritionSummary;

  NutritionSummary? get nutritionSummary => _nutritionSummary;

  //----------------------------------------------------------
  // Loading Helpers
  //----------------------------------------------------------

  void _startLoading() {
    _isLoading = true;
    _hasError = false;
    _errorMessage = null;
    notifyListeners();
  }

  void _stopLoading() {
    _isLoading = false;
    notifyListeners();
  }

  void _setError(dynamic error) {
    _isLoading = false;
    _hasError = true;
    _errorMessage = error.toString();
    notifyListeners();
  }

  //----------------------------------------------------------
  // Meal Categories
  //----------------------------------------------------------

  Future<void> loadMealCategories() async {
    try {
      _startLoading();

      _mealCategories = await _mealService.getMealCategories();

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Goal Categories
  //----------------------------------------------------------

  Future<void> loadGoalCategories() async {
    try {
      _startLoading();

      _goalCategories = await _mealService.getGoalCategories();

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Load All Meals
  //----------------------------------------------------------

  Future<void> loadMeals() async {
    try {
      _startLoading();

      _meals = await _mealService.getMeals();

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Load Meals By Category
  //----------------------------------------------------------

  Future<void> loadMealsByCategory(int categoryId) async {
    try {
      _startLoading();

      _meals = await _mealService.getMealsByCategory(categoryId);

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Load Meals By Goal
  //----------------------------------------------------------

  Future<void> loadMealsByGoal(int goalId) async {
    try {
      _startLoading();

      _meals = await _mealService.getMealsByGoal(goalId);

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Meal Details
  //----------------------------------------------------------

  Future<void> loadMealDetail(String mealId) async {
    try {
      _startLoading();

      _selectedMeal = await _mealService.getMealDetail(mealId);

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Load Today's Meals
  //----------------------------------------------------------

  Future<void> loadTodayMeals() async {
    try {
      _startLoading();

      _todayMeals = await _mealService.getTodayMeals();

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Load Meal History
  //----------------------------------------------------------

  Future<void> loadMealHistory() async {
    try {
      _startLoading();

      _mealHistory = await _mealService.getMealHistory();

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Load Nutrition Summary
  //----------------------------------------------------------

  Future<void> loadNutritionSummary() async {
    try {
      _startLoading();

      _nutritionSummary = await _mealService.getNutritionSummary();

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Load Dashboard
  //----------------------------------------------------------

  Future<void> loadDashboard() async {
    try {
      _startLoading();

      final results = await Future.wait([
        _mealService.getNutritionSummary(),
        _mealService.getTodayMeals(),
      ]);

      _nutritionSummary = results[0] as NutritionSummary;
      _todayMeals = results[1] as List<UserMeal>;

      _stopLoading();
    } catch (e) {
      _setError(e);
    }
  }

  //----------------------------------------------------------
  // Log Meal
  //----------------------------------------------------------

  Future<bool> logMeal({
    required String mealId,
    required double quantity,
    required DateTime mealTime,
    String? notes,
  }) async {
    try {
      _startLoading();

      await _mealService.logMeal(
        mealId: mealId,
        quantity: quantity,
        mealTime: mealTime,
        notes: notes,
      );

      await loadDashboard();

      _stopLoading();
      return true;
    } catch (e) {
      _setError(e);
      return false;
    }
  }

  //----------------------------------------------------------
  // Delete Meal
  //----------------------------------------------------------

  Future<bool> deleteMeal(String id) async {
    try {
      _startLoading();

      await _mealService.deleteMeal(id);

      await loadTodayMeals();
      await loadMealHistory();
      await loadNutritionSummary();

      _stopLoading();
      return true;
    } catch (e) {
      _setError(e);
      return false;
    }
  }

  //----------------------------------------------------------
  // Search Meals
  //----------------------------------------------------------

  List<Meal> searchMeals(String keyword) {
    if (keyword.trim().isEmpty) {
      return _meals;
    }

    final search = keyword.toLowerCase();

    return _meals.where((meal) {
      return meal.name.toLowerCase().contains(search) ||
          (meal.description ?? "").toLowerCase().contains(search);
    }).toList();
  }

  //----------------------------------------------------------
  // Meals By Goal
  //----------------------------------------------------------

  List<Meal> mealsByGoal(int goalId) {
    return _meals.where((m) => m.goalCategoryId == goalId).toList();
  }

  //----------------------------------------------------------
  // Meals By Category
  //----------------------------------------------------------

  List<Meal> mealsByCategory(int categoryId) {
    return _meals.where((m) => m.mealCategoryId == categoryId).toList();
  }

  //----------------------------------------------------------
  // Refresh Dashboard
  //----------------------------------------------------------

  Future<void> refreshDashboard() async {
    await loadDashboard();
  }

  //----------------------------------------------------------
  // Refresh History
  //----------------------------------------------------------

  Future<void> refreshHistory() async {
    await loadMealHistory();
  }

  //----------------------------------------------------------
  // Clear Selected Meal
  //----------------------------------------------------------

  void clearSelectedMeal() {
    _selectedMeal = null;
    notifyListeners();
  }

  //----------------------------------------------------------
  // Clear All Cached Data
  //----------------------------------------------------------

  void clear() {
    _mealCategories.clear();
    _goalCategories.clear();
    _meals.clear();
    _todayMeals.clear();
    _mealHistory.clear();

    _selectedMeal = null;
    _nutritionSummary = null;

    _isLoading = false;
    _hasError = false;
    _errorMessage = null;

    notifyListeners();
  }
}