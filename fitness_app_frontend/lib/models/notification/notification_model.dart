class NotificationModel {
  //----------------------------------------------------------
  // Properties
  //----------------------------------------------------------

  final String id;
  final String title;
  final String message;
  final String type;
  final String icon;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;
  final String timeAgo;

  //----------------------------------------------------------
  // Constructor
  //----------------------------------------------------------

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.icon,
    required this.isRead,
    required this.createdAt,
    this.readAt,
    required this.timeAgo,
  });

  //----------------------------------------------------------
  // From Json
  //----------------------------------------------------------

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json["id"] ?? "",
      title: json["title"] ?? "",
      message: json["message"] ?? "",
      type: json["type"] ?? "",
      icon: json["icon"] ?? "notifications",
      isRead: json["isRead"] ?? false,
      createdAt: DateTime.parse(json["createdAt"]),
      readAt: json["readAt"] != null
          ? DateTime.parse(json["readAt"])
          : null,
      timeAgo: json["timeAgo"] ?? "",
    );
  }

  //----------------------------------------------------------
  // To Json
  //----------------------------------------------------------

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "message": message,
      "type": type,
      "icon": icon,
      "isRead": isRead,
      "createdAt": createdAt.toIso8601String(),
      "readAt": readAt?.toIso8601String(),
      "timeAgo": timeAgo,
    };
  }

  //----------------------------------------------------------
  // Copy With
  //----------------------------------------------------------

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    String? icon,
    bool? isRead,
    DateTime? createdAt,
    DateTime? readAt,
    String? timeAgo,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      readAt: readAt ?? this.readAt,
      timeAgo: timeAgo ?? this.timeAgo,
    );
  }
}