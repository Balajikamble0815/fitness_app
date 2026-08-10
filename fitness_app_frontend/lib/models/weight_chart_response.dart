import 'chart_point.dart';

class WeightChartResponse {
  final List<ChartPoint> data;

  WeightChartResponse({
    required this.data,
  });

  factory WeightChartResponse.fromJson(
      Map<String, dynamic> json) {
    return WeightChartResponse(
      data: (json["data"] as List)
          .map((e) => ChartPoint.fromJson(e))
          .toList(),
    );
  }
}