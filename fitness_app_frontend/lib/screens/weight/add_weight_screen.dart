import 'package:flutter/material.dart';

import '../../models/weight_response.dart';
import '../../services/api_service.dart';

class AddWeightScreen extends StatefulWidget {
  final WeightResponse? weight;

  const AddWeightScreen({
    super.key,
    this.weight,
  });

  @override
  State<AddWeightScreen> createState() => _AddWeightScreenState();
}

class _AddWeightScreenState extends State<AddWeightScreen> {
  final _formKey = GlobalKey<FormState>();

  final ApiService _api = ApiService();

  final TextEditingController weightController =
      TextEditingController();

  final TextEditingController notesController =
      TextEditingController();

  bool isLoading = false;

  DateTime selectedDateTime = DateTime.now();

  bool get isEdit => widget.weight != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      weightController.text =
          widget.weight!.weight.toString();

      notesController.text =
          widget.weight!.notes ?? "";

      selectedDateTime =
          widget.weight!.recordedAt;
    }
  }

  @override
  void dispose() {
    weightController.dispose();
    notesController.dispose();
    super.dispose();
  }

  //----------------------------------------------------------
  // Pick Date
  //----------------------------------------------------------

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (date == null) return;

    setState(() {
      selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        selectedDateTime.hour,
        selectedDateTime.minute,
      );
    });
  }

  //----------------------------------------------------------
  // Pick Time
  //----------------------------------------------------------

  Future<void> pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay.fromDateTime(selectedDateTime),
    );

    if (time == null) return;

    setState(() {
      selectedDateTime = DateTime(
        selectedDateTime.year,
        selectedDateTime.month,
        selectedDateTime.day,
        time.hour,
        time.minute,
      );
    });
  }

  //----------------------------------------------------------
  // Save Weight
  //----------------------------------------------------------

  Future<void> saveWeight() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    bool success = false;

    try {
      final weight = double.parse(weightController.text);

      if (isEdit) {
        success = await _api.updateWeight(
          id: widget.weight!.id,
          weight: weight,
          notes: notesController.text.trim(),
          recordedAt: selectedDateTime,
        );
      } else {
        success = await _api.addWeight(
          weight: weight,
          notes: notesController.text.trim(),
          recordedAt: selectedDateTime,
        );
      }

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEdit
                  ? "Weight updated successfully."
                  : "Weight added successfully.",
            ),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Something went wrong."),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEdit
              ? "Update Weight"
              : "Add Weight",
        ),
        centerTitle: true,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            //--------------------------------------------------
            // Weight
            //--------------------------------------------------

            TextFormField(
              controller: weightController,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: "Weight (kg)",
                prefixIcon:
                    Icon(Icons.monitor_weight),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return "Enter your weight";
                }

                if (double.tryParse(value) == null) {
                  return "Invalid weight";
                }

                return null;
              },
            ),

            const SizedBox(height: 20),

            //--------------------------------------------------
            // Notes
            //--------------------------------------------------

            TextFormField(
              controller: notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: "Notes",
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            //--------------------------------------------------
            // Date
            //--------------------------------------------------

            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text("Date"),
              subtitle: Text(
                "${selectedDateTime.day}/${selectedDateTime.month}/${selectedDateTime.year}",
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: pickDate,
              ),
            ),

            const Divider(),

            //--------------------------------------------------
            // Time
            //--------------------------------------------------

            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text("Time"),
              subtitle: Text(
                TimeOfDay.fromDateTime(
                  selectedDateTime,
                ).format(context),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.edit),
                onPressed: pickTime,
              ),
            ),

            const SizedBox(height: 30),

            //--------------------------------------------------
            // Save Button
            //--------------------------------------------------

            SizedBox(
              height: 55,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : saveWeight,
                icon: isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Icon(
                        isEdit
                            ? Icons.edit
                            : Icons.save,
                      ),
                label: Text(
                  isLoading
                      ? "Please wait..."
                      : isEdit
                          ? "Update Weight"
                          : "Save Weight",
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}