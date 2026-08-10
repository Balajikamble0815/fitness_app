import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../models/weight_chart_response.dart';
import '../../services/api_service.dart';

class WeightChart extends StatefulWidget {
  const WeightChart({super.key});

  @override
  State<WeightChart> createState() => _WeightChartState();
}

class _WeightChartState extends State<WeightChart> {
  final ApiService _api = ApiService();

  WeightChartResponse? response;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadChart();
  }

  //----------------------------------------------------------
  // Load Chart
  //----------------------------------------------------------

  Future<void> loadChart() async {
    setState(() {
      isLoading = true;
    });

    response = await _api.getWeightChart();

    setState(() {
      isLoading = false;
    });
  }

  //----------------------------------------------------------
  // Refresh
  //----------------------------------------------------------

  Future<void> refresh() async {
    await loadChart();
  }

@override
Widget build(BuildContext context) {
  final hasData =
      response != null && response!.data.isNotEmpty;

  return Scaffold(
    appBar: AppBar(
      title: const Text("Weight Progress"),
      centerTitle: true,
    ),
    body: isLoading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : !hasData
            ? RefreshIndicator(
                onRefresh: refresh,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: 120),
                    Icon(
                      Icons.monitor_weight_outlined,
                      size: 90,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 20),
                    Center(
                      child: Text(
                        "No Weight Data Found",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 30),
                        child: Text(
                          "Start logging your weight to view your progress chart.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: refresh,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Your existing Card + Chart code
                  ],
                ),
              ),
  );
}
}