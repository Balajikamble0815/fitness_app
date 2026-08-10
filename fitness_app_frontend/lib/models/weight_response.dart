class WeightResponse {
  final String id;
  final double weight;
  final String? notes;
  final DateTime recordedAt;
  final DateTime createdAt;
  final double bmi;
  final double? weightChange;
  final bool isGain;
  final bool isLoss;

  WeightResponse({
    required this.id,
    required this.weight,
    this.notes,
    required this.recordedAt,
    required this.createdAt,
    required this.bmi,
    this.weightChange,
    required this.isGain,
    required this.isLoss,
  });

  factory WeightResponse.fromJson(Map<String, dynamic> json) {
    return WeightResponse(
      id: json['id'] ?? '',
      weight: (json['weight'] ?? 0).toDouble(),
      notes: json['notes'],
      recordedAt: DateTime.parse(json['recordedAt']),
      createdAt: DateTime.parse(json['createdAt']),
      bmi: (json['bmi'] ?? 0).toDouble(),
      weightChange: json['weightChange'] != null
          ? (json['weightChange'] as num).toDouble()
          : null,
      isGain: json['isGain'] ?? false,
      isLoss: json['isLoss'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'weight': weight,
      'notes': notes,
      'recordedAt': recordedAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'bmi': bmi,
      'weightChange': weightChange,
      'isGain': isGain,
      'isLoss': isLoss,
    };
  }
}