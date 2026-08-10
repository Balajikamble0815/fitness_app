import 'package:fitness_app/screens/auth/login_screen.dart';
import 'package:fitness_app/screens/dailygoal/daily_goal_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/profile_response.dart';
import '../../models/update_profile_request.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  //-------------------------------------------------------
  // API
  //-------------------------------------------------------

  final ApiService apiService = ApiService();

  //-------------------------------------------------------
  // Form
  //-------------------------------------------------------

  final _formKey = GlobalKey<FormState>();

  //-------------------------------------------------------
  // Controllers
  //-------------------------------------------------------

  final nameController = TextEditingController();

  final emailController = TextEditingController();

  final heightController = TextEditingController();

  final weightController = TextEditingController();

  final targetWeightController = TextEditingController();

  final stepGoalController = TextEditingController();

  final waterGoalController = TextEditingController();
  final workoutGoalController = TextEditingController();

  final calorieGoalController = TextEditingController();
  //-------------------------------------------------------
  // Variables
  //-------------------------------------------------------

  bool isLoading = true;

  bool isSaving = false;

  String gender = "Male";

  String activityLevel = "Moderate";

  DateTime? selectedDate;

  //-------------------------------------------------------
  // Init
  //-------------------------------------------------------

  @override
  void initState() {
    super.initState();

    loadProfile();
  }

  //-------------------------------------------------------
  // Load Profile
  //-------------------------------------------------------

  Future<void> loadProfile() async {
    final profile = await apiService.getProfile();

    if (profile != null) {
      nameController.text = profile.fullName;

      emailController.text = profile.email;

      heightController.text = profile.height?.toString() ?? "";

      weightController.text = profile.weight?.toString() ?? "";

      targetWeightController.text = profile.targetWeight?.toString() ?? "";

      stepGoalController.text = profile.dailyStepGoal.toString();

      waterGoalController.text = profile.dailyWaterGoal.toString();
      workoutGoalController.text = profile.weeklyWorkoutGoal.toString();

      calorieGoalController.text = profile.dailyCalorieGoal.toString();

      gender = profile.gender ?? "Male";

      activityLevel = profile.activityLevel;

      selectedDate = profile.dateOfBirth;
    }

    setState(() {
      isLoading = false;
    });
  }

  //-------------------------------------------------------
  // Date Picker
  //-------------------------------------------------------

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("token");

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> showLogoutDialog() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 253, 99, 99),
            ),
            onPressed: () async {
              Navigator.pop(context);
              await logout();
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }
  //-------------------------------------------------------
  // Save Profile
  //-------------------------------------------------------

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select Date of Birth")),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final request = UpdateProfileRequest(
      fullName: nameController.text.trim(),
      gender: gender,
      dateOfBirth: selectedDate!,
      height: double.parse(heightController.text),
      weight: double.parse(weightController.text),
      targetWeight: double.parse(targetWeightController.text),
      dailyStepGoal: int.parse(stepGoalController.text),
      dailyWaterGoal: int.parse(waterGoalController.text),
      weeklyWorkoutGoal: int.parse(workoutGoalController.text),
      dailyCalorieGoal: int.parse(calorieGoalController.text),
      activityLevel: activityLevel,
      profileImage: null,
    );

    bool success = await apiService.updateProfile(request);

    setState(() {
      isSaving = false;
    });

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Profile Updated Successfully"),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text("Failed to Update Profile"),
        ),
      );
    }
  }

  //-------------------------------------------------------
  // Dispose
  //-------------------------------------------------------

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    heightController.dispose();
    weightController.dispose();
    targetWeightController.dispose();
    stepGoalController.dispose();
    waterGoalController.dispose();
    workoutGoalController.dispose();

    calorieGoalController.dispose();

    super.dispose();
  }

  //-------------------------------------------------------
  // Build
  //-------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Profile"), centerTitle: true),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      //--------------------------------------------------
                      // Profile Image
                      //--------------------------------------------------
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          const CircleAvatar(
                            radius: 55,
                            backgroundColor: Colors.green,
                            child: Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 60,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              // Image Picker Later
                            },
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      //--------------------------------------------------
                      // Full Name
                      //--------------------------------------------------
                      CustomTextField(
                        controller: nameController,
                        label: "Full Name",
                        hint: "Enter Full Name",
                        icon: Icons.person,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Full Name is required";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Email (Read Only)
                      //--------------------------------------------------
                      CustomTextField(
                        controller: emailController,
                        label: "Email",
                        hint: "",
                        icon: Icons.email,
                        readOnly: true,
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Gender
                      //--------------------------------------------------
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Gender",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile(
                              title: const Text("Male"),
                              value: "Male",
                              groupValue: gender,
                              onChanged: (value) {
                                setState(() {
                                  gender = value!;
                                });
                              },
                            ),
                          ),
                          Expanded(
                            child: RadioListTile(
                              title: const Text("Female"),
                              value: "Female",
                              groupValue: gender,
                              onChanged: (value) {
                                setState(() {
                                  gender = value!;
                                });
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Date Of Birth
                      //--------------------------------------------------
                      ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(),
                        ),
                        leading: const Icon(Icons.calendar_month),
                        title: Text(
                          selectedDate == null
                              ? "Select Date Of Birth"
                              : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                        ),
                        trailing: const Icon(Icons.arrow_drop_down),
                        onTap: pickDate,
                      ),

                      const SizedBox(height: 25),

                      //--------------------------------------------------
                      // Height
                      //--------------------------------------------------
                      CustomTextField(
                        controller: heightController,
                        label: "Height (cm)",
                        hint: "Enter Height",
                        icon: Icons.height,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Height is required";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Weight
                      //--------------------------------------------------
                      CustomTextField(
                        controller: weightController,
                        label: "Current Weight (kg)",
                        hint: "Enter Weight",
                        icon: Icons.monitor_weight,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Weight is required";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Target Weight
                      //--------------------------------------------------
                      CustomTextField(
                        controller: targetWeightController,
                        label: "Target Weight (kg)",
                        hint: "Enter Target Weight",
                        icon: Icons.flag,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Target Weight is required";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Daily Step Goal
                      //--------------------------------------------------
                      CustomTextField(
                        controller: stepGoalController,
                        label: "Daily Step Goal",
                        hint: "10000",
                        icon: Icons.directions_walk,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Step Goal is required";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      //--------------------------------------------------
                      // Daily Water Goal
                      //--------------------------------------------------
                      CustomTextField(
                        controller: waterGoalController,
                        label: "Daily Water Goal (ml)",
                        hint: "3000",
                        icon: Icons.water_drop,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Water Goal is required";
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: workoutGoalController,
                        label: "Weekly Workout Goal",
                        hint: "5",
                        icon: Icons.fitness_center,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Workout Goal is required";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      CustomTextField(
                        controller: calorieGoalController,
                        label: "Daily Calorie Goal",
                        hint: "2000",
                        icon: Icons.local_fire_department,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Daily Calorie Goal is required";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      //--------------------------------------------------
                      // Activity Level
                      //--------------------------------------------------
                      DropdownButtonFormField<String>(
                        value: activityLevel,
                        decoration: InputDecoration(
                          labelText: "Activity Level",
                          prefixIcon: const Icon(Icons.local_fire_department),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: "Sedentary",
                            child: Text("Sedentary"),
                          ),
                          DropdownMenuItem(
                            value: "Light",
                            child: Text("Light"),
                          ),
                          DropdownMenuItem(
                            value: "Moderate",
                            child: Text("Moderate"),
                          ),
                          DropdownMenuItem(
                            value: "Active",
                            child: Text("Active"),
                          ),
                          DropdownMenuItem(
                            value: "Very Active",
                            child: Text("Very Active"),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() {
                            activityLevel = value!;
                          });
                        },
                      ),

                      const SizedBox(height: 35),

                      //--------------------------------------------------
                      // Save Button
                      //--------------------------------------------------
                      SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text: isSaving ? "Please Wait..." : "SAVE PROFILE",
                          onPressed: isSaving ? null : () => saveProfile(),
                        ),
                      ),

                      const SizedBox(height: 30),
                      Card(
  elevation: 2,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  child: Column(
    children: [

      const ListTile(
        leading: Icon(Icons.flag),
        title: Text(
          "Daily Goals",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      const Divider(),

      ListTile(
        leading: const Icon(Icons.restaurant),
        title: const Text("Nutrition Goals"),
        subtitle: const Text("Protein • Carbs • Fat"),
        trailing: const Icon(Icons.chevron_right),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const DailyGoalScreen(),
            ),
          );
        },
      ),
    ],
  ),
),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Account",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.lock_outline),
                              title: const Text("Change Password"),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                // TODO: Navigate to Change Password Screen
                              },
                            ),

                            const Divider(height: 1),

                            ListTile(
                              leading: const Icon(
                                Icons.logout,
                                color: Colors.red,
                              ),
                              title: const Text(
                                "Logout",
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                showLogoutDialog();
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Version 1.0.0",
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
