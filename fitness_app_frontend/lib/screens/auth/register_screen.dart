import 'package:flutter/material.dart';

import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../services/api_service.dart';
import '../../models/register_request.dart';
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final heightController = TextEditingController();
final weightController = TextEditingController();
final ApiService apiService = ApiService();
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  // 👇 Add it here
  bool isLoading = false;
  String gender = "Male";

  DateTime? selectedDate;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1980),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

Future<void> register() async {
  if (!_formKey.currentState!.validate()) return;

  if (selectedDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please select Date of Birth")),
    );
    return;
  }

  setState(() {
    isLoading = true;
  });

  try {
    final request = RegisterRequest(
      fullName: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text,
      gender: gender,
      dateOfBirth: selectedDate!,
      height: double.parse(heightController.text),
      weight: double.parse(weightController.text),
    );

    bool success = await apiService.register(request);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration Successful")),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration Failed")),
      );
    }
  } catch (e) {
    print("ERROR: $e");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );
  } finally {
    setState(() {
      isLoading = false;
    });
  }
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Account")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [

                CustomTextField(
                  controller: nameController,
                  label: "Full Name",
                  hint: "Enter Full Name",
                  icon: Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Name Required";
                    }
                    if (value.length < 3) {
                      return "Minimum 3 characters";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 15),

                CustomTextField(
                  controller: emailController,
                  label: "Email",
                  hint: "Enter Email",
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Email Required";
                    }

                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$',
                    ).hasMatch(value)) {
                      return "Invalid Email";
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                CustomTextField(
                  controller: passwordController,
                  label: "Password",
                  hint: "Enter Password",
                  icon: Icons.lock,
                  obscureText: hidePassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        hidePassword = !hidePassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Password Required";
                    }

                    if (value.length < 6) {
                      return "Minimum 6 characters";
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 15),

                CustomTextField(
                  controller: confirmPasswordController,
                  label: "Confirm Password",
                  hint: "Confirm Password",
                  icon: Icons.lock,
                  obscureText: hideConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      hideConfirmPassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        hideConfirmPassword = !hideConfirmPassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value != passwordController.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Gender",
                    style: TextStyle(fontWeight: FontWeight.bold),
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

                ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(),
                  ),
                  leading: const Icon(Icons.calendar_month),
                  title: Text(
                    selectedDate == null
                        ? "Select Date of Birth"
                        : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                  ),
                  onTap: pickDate,
                ),

                const SizedBox(height: 30),

                const SizedBox(height: 15),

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

    final height = double.tryParse(value);
    if (height == null || height <= 0) {
      return "Enter a valid height";
    }

    return null;
  },
),

const SizedBox(height: 15),

CustomTextField(
  controller: weightController,
  label: "Weight (kg)",
  hint: "Enter Weight",
  icon: Icons.monitor_weight,
  keyboardType: TextInputType.number,
  validator: (value) {
    if (value == null || value.isEmpty) {
      return "Weight is required";
    }

    final weight = double.tryParse(value);
    if (weight == null || weight <= 0) {
      return "Enter a valid weight";
    }

    return null;
  },
),
const SizedBox(height: 15),
CustomButton(
  text: isLoading ? "Please Wait..." : "REGISTER",
  onPressed: isLoading ? () {} : register,
),

                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Already have an account?"),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text("Login"),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}