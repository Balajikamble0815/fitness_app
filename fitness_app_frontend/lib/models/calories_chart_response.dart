import 'chart_point.dart';

class CaloriesChartResponse {
  final List<ChartPoint> data;

  CaloriesChartResponse({
    required this.data,
  });

  factory CaloriesChartResponse.fromJson(
      Map<String, dynamic> json) {
    return CaloriesChartResponse(
      data: (json["data"] as List)
          .map((e) => ChartPoint.fromJson(e))
          .toList(),
    );
  }
}