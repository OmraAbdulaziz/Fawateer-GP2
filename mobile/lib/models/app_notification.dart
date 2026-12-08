/// One entry of the in-app notification list.
class AppNotification {
  final int id;
  final String type; // NEW_RECEIPT or DEADLINE
  final String title;
  final String body;
  final int? receiptId;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.receiptId,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'],
      type: json['type'],
      title: json['title'],
      body: json['body'],
      receiptId: json['receiptId'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
