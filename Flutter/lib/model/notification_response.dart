class NotificationResponse {
  final String id;
  final String title;
  final String message;
  final DateTime date;
  final bool isRead;
  final int type; // ✅ added

  NotificationResponse({
    required this.id,
    required this.title,
    required this.message,
    required this.date,
    required this.isRead,
    required this.type, // ✅ added
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      id: json["id"],
      title: json["title"],
      message: json["message"],
      date: DateTime.parse(json["date"]),
      isRead: json["isRead"],
      type: json["type"] ?? 0, // ✅ added
    );
  }
}