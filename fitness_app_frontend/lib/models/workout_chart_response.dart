import 'chart_point.dart';

class WorkoutChartResponse {
  final List<ChartPoint> data;

  WorkoutChartResponse({
    required this.data,
  });

  factory WorkoutChartResponse.fromJson(
      Map<String, dynamic> json) {
    return WorkoutChartResponse(
      data: (json["data"] as List)
          .map((e) => ChartPoint.fromJson(e))
          .toList(),
    );
  }
}