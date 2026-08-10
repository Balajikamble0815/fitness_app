import 'package:flutter/material.dart';

import '../../models/meal/meal_detail.dart';
import '../../services/meal_service.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;

  const MealDetailScreen({
    super.key,
    required this.mealId,
  });

  @override
  State<MealDetailScreen> createState() =>
      _MealDetailScreenState();
}

class _MealDetailScreenState
    extends State<MealDetailScreen> {
  final MealService _mealService = MealService();

  MealDetail? meal;

  bool isLoading = true;

  bool hasError = false;

  //----------------------------------------------------------
  // Quantity
  //----------------------------------------------------------

  double quantity = 1;

  //----------------------------------------------------------
  // Meal Time
  //----------------------------------------------------------

  DateTime mealTime = DateTime.now();

  //----------------------------------------------------------
  // Notes
  //----------------------------------------------------------

  final TextEditingController notesController =
      TextEditingController();

  //----------------------------------------------------------
  // Init
  //----------------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadMeal();
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  //----------------------------------------------------------
  // Load Meal
  //----------------------------------------------------------

  Future<void> loadMeal() async {
    try {
      setState(() {
        isLoading = true;
        hasError = false;
      });

      meal = await _mealService.getMealDetail(
        widget.mealId,
      );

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

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refresh() async {
    await loadMeal();
  }

  //----------------------------------------------------------
  // Pick Meal Time
  //----------------------------------------------------------

  Future<void> pickMealTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        mealTime,
      ),
    );

    if (time == null) return;

    setState(() {
      mealTime = DateTime(
        mealTime.year,
        mealTime.month,
        mealTime.day,
        time.hour,
        time.minute,
      );
    });
  }

  //----------------------------------------------------------
  // Build
  //----------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),

      appBar: AppBar(
        title: const Text("Meal Details"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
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
          onPressed: loadMeal,
          child: const Text("Retry"),
        ),
      );
    }

    if (meal == null) {
      return const Center(
        child: Text("Meal not found"),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: SingleChildScrollView(
        physics:
            const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            //------------------------------------
            // Hero Image
            //------------------------------------

            _buildHeaderImage(),

            //------------------------------------
            // Content
            //------------------------------------

            Padding(
              padding:
                  const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [

                  //--------------------------------
                  // Nutrition
                  //--------------------------------

                  _buildNutritionCard(),

                  const SizedBox(height: 20),

                  //--------------------------------
                  // Quantity
                  //--------------------------------

                  _buildQuantitySelector(),

                  const SizedBox(height: 20),

                  //--------------------------------
                  // Meal Time
                  //--------------------------------

                  _buildMealTime(),

                  const SizedBox(height: 20),

                  //--------------------------------
                  // Ingredients
                  //--------------------------------

                  _buildIngredients(),

                  const SizedBox(height: 20),

                  //--------------------------------
                  // Recipe
                  //--------------------------------

                  _buildRecipeSteps(),

                  const SizedBox(height: 20),

                  //--------------------------------
                  // Notes
                  //--------------------------------

                  _buildNotes(),

                  const SizedBox(height: 30),

                  //--------------------------------
                  // Log Meal
                  //--------------------------------

                  _buildLogButton(),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  //----------------------------------------------------------
  // Placeholder Widgets
  //----------------------------------------------------------

//----------------------------------------------------------
// Header Image
//----------------------------------------------------------

Widget _buildHeaderImage() {
  return Stack(
    children: [
      meal!.imageUrl != null && meal!.imageUrl!.isNotEmpty
          ? Image.network(
              meal!.imageUrl!,
              width: double.infinity,
              height: 260,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imagePlaceholder(),
            )
          : _imagePlaceholder(),

      Positioned(
        left: 20,
        right: 20,
        bottom: 20,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(.55),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                meal!.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                meal!.description ?? "",
                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

////////////////////////////////////////////////////////////
/// Nutrition Card
////////////////////////////////////////////////////////////

Widget _buildNutritionCard() {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.05),
          blurRadius: 10,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text(
          "Nutrition",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),

        const SizedBox(height: 18),

        Row(
          children: [

            Expanded(
              child: _nutritionTile(
                "Calories",
                "${(meal!.calories * quantity).round()}",
                Colors.orange,
                Icons.local_fire_department,
              ),
            ),

            Expanded(
              child: _nutritionTile(
                "Protein",
                "${(meal!.protein * quantity).toStringAsFixed(1)} g",
                Colors.red,
                Icons.fitness_center,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [

            Expanded(
              child: _nutritionTile(
                "Carbs",
                "${(meal!.carbs * quantity).toStringAsFixed(1)} g",
                Colors.blue,
                Icons.rice_bowl,
              ),
            ),

            Expanded(
              child: _nutritionTile(
                "Fat",
                "${(meal!.fat * quantity).toStringAsFixed(1)} g",
                Colors.purple,
                Icons.opacity,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        _nutritionTile(
          "Fiber",
          "${(meal!.fiber * quantity).toStringAsFixed(1)} g",
          Colors.green,
          Icons.eco,
        ),
      ],
    ),
  );
}

////////////////////////////////////////////////////////////
/// Nutrition Tile
////////////////////////////////////////////////////////////

Widget _nutritionTile(
  String title,
  String value,
  Color color,
  IconData icon,
) {
  return Container(
    margin: const EdgeInsets.all(4),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color.withOpacity(.08),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Row(
      children: [

        CircleAvatar(
          radius: 20,
          backgroundColor: color.withOpacity(.15),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [

              Text(
                title,
                style: const TextStyle(
                  color: Colors.grey,
                ),
              ),

              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

////////////////////////////////////////////////////////////
/// Quantity Selector
////////////////////////////////////////////////////////////

Widget _buildQuantitySelector() {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [

        const Text(
          "Quantity",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const Spacer(),

        IconButton(
          icon: const Icon(Icons.remove_circle),
          color: Colors.red,
          onPressed: () {
            if (quantity > 0.5) {
              setState(() {
                quantity -= 0.5;
              });
            }
          },
        ),

        Text(
          quantity.toStringAsFixed(1),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        IconButton(
          icon: const Icon(Icons.add_circle),
          color: Colors.green,
          onPressed: () {
            setState(() {
              quantity += 0.5;
            });
          },
        ),
      ],
    ),
  );
}

////////////////////////////////////////////////////////////
/// Meal Time
////////////////////////////////////////////////////////////

Widget _buildMealTime() {
  return InkWell(
    onTap: pickMealTime,
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [

          const Icon(
            Icons.schedule,
            color: Colors.blue,
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                const Text(
                  "Meal Time",
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),

                Text(
                  "${mealTime.hour.toString().padLeft(2, '0')}:${mealTime.minute.toString().padLeft(2, '0')}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),

          const Icon(Icons.edit),
        ],
      ),
    ),
  );
}

////////////////////////////////////////////////////////////
/// Image Placeholder
////////////////////////////////////////////////////////////

Widget _imagePlaceholder() {
  return Container(
    width: double.infinity,
    height: 260,
    color: Colors.grey.shade300,
    child: const Center(
      child: Icon(
        Icons.restaurant,
        size: 70,
        color: Colors.grey,
      ),
    ),
  );
}
 //----------------------------------------------------------
// Ingredients
//----------------------------------------------------------

Widget _buildIngredients() {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.05),
          blurRadius: 10,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text(
          "Ingredients",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 16),

        ...meal!.ingredients.map(
          (ingredient) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [

                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 18,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    ingredient.ingredientName,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ),

                Text(
                  "${ingredient.quantity} ${ingredient.unit}",
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

////////////////////////////////////////////////////////////
/// Recipe Steps
////////////////////////////////////////////////////////////

Widget _buildRecipeSteps() {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.05),
          blurRadius: 10,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text(
          "Recipe",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 18),

        ...meal!.steps.map(
          (step) => Container(
            margin: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.green,
                  child: Text(
                    step.stepNumber.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 15),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      Text(
                        step.instruction,
                        style: const TextStyle(
                          fontSize: 16,
                        ),
                      ),

                      if (step.imageUrl != null &&
                          step.imageUrl!.isNotEmpty)
                        Padding(
                          padding:
                              const EdgeInsets.only(
                                  top: 10),
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(
                                    12),
                            child: Image.network(
                              step.imageUrl!,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (_, __, ___) =>
                                      const SizedBox(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

////////////////////////////////////////////////////////////
/// Notes
////////////////////////////////////////////////////////////

Widget _buildNotes() {
  return Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.05),
          blurRadius: 10,
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        const Text(
          "Notes",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),

        const SizedBox(height: 15),

        TextField(
          controller: notesController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText:
                "Add notes about this meal...",
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(15),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    ),
  );
}
//----------------------------------------------------------
// Loading
//----------------------------------------------------------

bool isSaving = false;

////////////////////////////////////////////////////////////
/// Log Meal Button
////////////////////////////////////////////////////////////

Widget _buildLogButton() {
  return SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton.icon(
      icon: isSaving
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.restaurant),

      label: Text(
        isSaving ? "Logging..." : "Log Meal",
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),

      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),

      onPressed: isSaving ? null : logMeal,
    ),
  );
}

////////////////////////////////////////////////////////////
/// Log Meal
////////////////////////////////////////////////////////////

Future<void> logMeal() async {
  if (meal == null) return;

  try {
    setState(() {
      isSaving = true;
    });

    await _mealService.logMeal(
      mealId: meal!.id,
      quantity: quantity,
      mealTime: mealTime,
      notes: notesController.text.trim().isEmpty
          ? null
          : notesController.text.trim(),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Colors.green,
        content: Text("Meal logged successfully."),
      ),
    );

    Navigator.pop(context, true);
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.red,
        content: Text(e.toString()),
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        isSaving = false;
      });
    }
  }
}
}