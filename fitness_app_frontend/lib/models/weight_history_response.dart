import 'weight_response.dart';

class WeightHistoryResponse {
  final double currentWeight;
  final double startingWeight;
  final double highestWeight;
  final double lowestWeight;
  final double totalWeightChange;
  final int totalEntries;
  final List<WeightResponse> history;

  WeightHistoryResponse({
    required this.currentWeight,
    required this.startingWeight,
    required this.highestWeight,
    required this.lowestWeight,
    required this.totalWeightChange,
    required this.totalEntries,
    required this.history,
  });

  factory WeightHistoryResponse.fromJson(Map<String, dynamic> json) {
    return WeightHistoryResponse(
      currentWeight: (json['currentWeight'] ?? 0).toDouble(),
      startingWeight: (json['startingWeight'] ?? 0).toDouble(),
      highestWeight: (json['highestWeight'] ?? 0).toDouble(),
      lowestWeight: (json['lowestWeight'] ?? 0).toDouble(),
      totalWeightChange: (json['totalWeightChange'] ?? 0).toDouble(),
      totalEntries: json['totalEntries'] ?? 0,
      history: (json['history'] as List<dynamic>? ?? [])
          .map((e) => WeightResponse.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentWeight': currentWeight,
      'startingWeight': startingWeight,
      'highestWeight': highestWeight,
      'lowestWeight': lowestWeight,
      'totalWeightChange': totalWeightChange,
      'totalEntries': totalEntries,
      'history': history.map((e) => e.toJson()).toList(),
    };
  }
}