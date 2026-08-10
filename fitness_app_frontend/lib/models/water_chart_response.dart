import 'chart_point.dart';

class WaterChartResponse {
  final List<ChartPoint> data;

  WaterChartResponse({
    required this.data,
  });

  factory WaterChartResponse.fromJson(
      Map<String, dynamic> json) {
    return WaterChartResponse(
      data: (json["data"] as List)
          .map((e) => ChartPoint.fromJson(e))
          .toList(),
    );
  }
}