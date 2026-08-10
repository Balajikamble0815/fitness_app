import 'package:fitness_app/models/dailygoal/daily_goal.dart';
import 'package:fitness_app/models/dailygoal/daily_goal_progress.dart';
import 'package:flutter/material.dart';

import '../../services/daily_goal_service.dart';
import '../../widgets/goal_input_card.dart';
import '../../widgets/goal_progress_card.dart';

class DailyGoalScreen extends StatefulWidget {
  const DailyGoalScreen({super.key});

  @override
  State<DailyGoalScreen> createState() => _DailyGoalScreenState();
}

class _DailyGoalScreenState extends State<DailyGoalScreen> {
  final DailyGoalService _service = DailyGoalService();

  //----------------------------------------------------------
  // Controllers
  //----------------------------------------------------------

  final caloriesController = TextEditingController();
  final stepsController = TextEditingController();
  final waterController = TextEditingController();
  final workoutController = TextEditingController();
  final proteinController = TextEditingController();
  final carbsController = TextEditingController();
  final fatController = TextEditingController();

  //----------------------------------------------------------
  // Data
  //----------------------------------------------------------

  DailyGoal? dailyGoal;
  DailyGoalProgress? progress;

  bool isLoading = true;
  bool isSaving = false;

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();
    loadData();
  }

  //----------------------------------------------------------
  // Load Goal & Progress
  //----------------------------------------------------------

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
    });

    try {
      dailyGoal = await _service.getDailyGoal();

      progress = await _service.getProgress();

      if (dailyGoal != null) {
        caloriesController.text =
            dailyGoal!.caloriesGoal.toString();

        stepsController.text =
            dailyGoal!.stepsGoal.toString();

        waterController.text =
            dailyGoal!.waterGoal.toString();

        workoutController.text =
            dailyGoal!.workoutMinutesGoal.toString();

        proteinController.text =
            dailyGoal!.proteinGoal.toString();

        carbsController.text =
            dailyGoal!.carbsGoal.toString();

        fatController.text =
            dailyGoal!.fatGoal.toString();
      }
    } catch (e) {
      debugPrint(e.toString());

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
          ),
        );
      }
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  //----------------------------------------------------------
  // Save Goal
  //----------------------------------------------------------
//----------------------------------------------------------
// Save Goal
//----------------------------------------------------------

Future<void> saveGoal() async {
  FocusScope.of(context).unfocus();

  //----------------------------------------------------------
  // Validation
  //----------------------------------------------------------

  if (caloriesController.text.isEmpty ||
      stepsController.text.isEmpty ||
      waterController.text.isEmpty ||
      workoutController.text.isEmpty ||
      proteinController.text.isEmpty ||
      carbsController.text.isEmpty ||
      fatController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please fill all fields."),
      ),
    );
    return;
  }

  setState(() {
    isSaving = true;
  });

  try {
    bool success = false;

    if (dailyGoal == null) {
      //----------------------------------------------------------
      // Create Goal
      //----------------------------------------------------------

      success = await _service.createGoal(
        caloriesGoal: int.parse(caloriesController.text),
        stepsGoal: int.parse(stepsController.text),
        waterGoal: int.parse(waterController.text),
        workoutMinutesGoal:
            int.parse(workoutController.text),

        proteinGoal:
            double.parse(proteinController.text),

        carbsGoal:
            double.parse(carbsController.text),

        fatGoal:
            double.parse(fatController.text),
      );
    } else {
      //----------------------------------------------------------
      // Update Goal
      //----------------------------------------------------------

      success = await _service.updateGoal(
        caloriesGoal: int.parse(caloriesController.text),
        stepsGoal: int.parse(stepsController.text),
        waterGoal: int.parse(waterController.text),
        workoutMinutesGoal:
            int.parse(workoutController.text),

        proteinGoal:
            double.parse(proteinController.text),

        carbsGoal:
            double.parse(carbsController.text),

        fatGoal:
            double.parse(fatController.text),
      );
    }

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              dailyGoal == null
                  ? "Daily goal created successfully."
                  : "Daily goal updated successfully.",
            ),
          ),
        );
      }

      await loadData();
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Unable to save daily goal.",
            ),
          ),
        );
      }
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  if (mounted) {
    setState(() {
      isSaving = false;
    });
  }
}

@override
void dispose() {
  caloriesController.dispose();
  stepsController.dispose();
  waterController.dispose();
  workoutController.dispose();
  proteinController.dispose();
  carbsController.dispose();
  fatController.dispose();

  super.dispose();
}

  //----------------------------------------------------------
  // Build
  //----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Goals"),
        centerTitle: true,
      ),

      body: RefreshIndicator(
        onRefresh: loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(
            top: 15,
            bottom: 100,
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
  //----------------------------------------------------------
  // Header
  //----------------------------------------------------------

  const Padding(
    padding: EdgeInsets.symmetric(horizontal: 16),
    child: Text(
      "Set Your Daily Goals",
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),

  const SizedBox(height: 6),

  const Padding(
    padding: EdgeInsets.symmetric(horizontal: 16),
    child: Text(
      "Define your daily fitness and nutrition targets.",
      style: TextStyle(
        color: Colors.grey,
        fontSize: 15,
      ),
    ),
  ),

  const SizedBox(height: 20),

  //----------------------------------------------------------
  // Goal Inputs
  //----------------------------------------------------------

 if (progress != null) ...[
  //----------------------------------------------------------
  // Calories
  //----------------------------------------------------------

  GoalProgressCard(
    title: "Calories",
    unit: "kcal",
    icon: Icons.local_fire_department,
    color: Colors.orange,
    current: progress!.caloriesConsumed.toDouble(),
    goal: progress!.caloriesGoal.toDouble(),
    progress: progress!.caloriesProgress,
  ),

  //----------------------------------------------------------
  // Steps
  //----------------------------------------------------------

  GoalProgressCard(
    title: "Steps",
    unit: "steps",
    icon: Icons.directions_walk,
    color: Colors.blue,
    current: progress!.stepsCompleted.toDouble(),
    goal: progress!.stepsGoal.toDouble(),
    progress: progress!.stepsProgress,
  ),

  //----------------------------------------------------------
  // Water
  //----------------------------------------------------------

  GoalProgressCard(
    title: "Water",
    unit: "ml",
    icon: Icons.water_drop,
    color: Colors.cyan,
    current: progress!.waterConsumed.toDouble(),
    goal: progress!.waterGoal.toDouble(),
    progress: progress!.waterProgress,
  ),

  //----------------------------------------------------------
  // Workout
  //----------------------------------------------------------

  GoalProgressCard(
    title: "Workout",
    unit: "min",
    icon: Icons.fitness_center,
    color: Colors.red,
    current: progress!.workoutMinutesCompleted.toDouble(),
    goal: progress!.workoutMinutesGoal.toDouble(),
    progress: progress!.workoutProgress,
  ),

  //----------------------------------------------------------
  // Protein
  //----------------------------------------------------------

  GoalProgressCard(
    title: "Protein",
    unit: "g",
    icon: Icons.egg_alt,
    color: Colors.green,
    current: progress!.proteinConsumed,
    goal: progress!.proteinGoal,
    progress: progress!.proteinProgress,
  ),

  //----------------------------------------------------------
  // Carbs
  //----------------------------------------------------------

  GoalProgressCard(
    title: "Carbs",
    unit: "g",
    icon: Icons.rice_bowl,
    color: Colors.deepOrange,
    current: progress!.carbsConsumed,
    goal: progress!.carbsGoal,
    progress: progress!.carbsProgress,
  ),

  //----------------------------------------------------------
  // Fat
  //----------------------------------------------------------

  GoalProgressCard(
    title: "Fat",
    unit: "g",
    icon: Icons.opacity,
    color: Colors.purple,
    current: progress!.fatConsumed,
    goal: progress!.fatGoal,
    progress: progress!.fatProgress,
  ),
] else ...[
  const Padding(
    padding: EdgeInsets.symmetric(vertical: 40),
    child: Center(
      child: Text(
        "No progress available.\nCreate your daily goal first.",
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.grey,
          fontSize: 16,
        ),
      ),
    ),
  ),
],
 const SizedBox(height: 25),

  //----------------------------------------------------------
  // Progress Header
  //----------------------------------------------------------

  const Padding(
    padding: EdgeInsets.symmetric(horizontal: 16),
    child: Text(
      "Today's Progress",
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),

  const SizedBox(height: 15),

  // Progress cards will be added in Part 3.
],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: isSaving
                  ? null
                  : saveGoal,
              icon: isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child:
                          CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save),

              label: Text(
                isSaving
                    ? "Saving..."
                    : "Save Goals",
              ),
            ),
          ),
        ),
      ),
    );
  }
}