class StartWorkoutResponse {
  final String id;
  final DateTime startTime;
  final String status;

  StartWorkoutResponse({
    required this.id,
    required this.startTime,
    required this.status,
  });

  factory StartWorkoutResponse.fromJson(Map<String, dynamic> json) {
    return StartWorkoutResponse(
      id: json["id"],
      startTime: DateTime.parse(json["startTime"]),
      status: json["status"],
    );
  }
}