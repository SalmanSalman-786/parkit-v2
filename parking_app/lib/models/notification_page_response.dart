import 'notification_model.dart';

class NotificationPageResponse {
  final List<NotificationModel> notifications;
  final int currentPage;
  final int totalPages;
  final bool hasNext;

  NotificationPageResponse({
    required this.notifications,
    required this.currentPage,
    required this.totalPages,
    required this.hasNext,
  });

  factory NotificationPageResponse.fromJson(Map<String, dynamic> json) {
    return NotificationPageResponse(
      notifications: (json["content"] as List)
          .map((e) => NotificationModel.fromJson(e))
          .toList(),
      currentPage: json["currentPage"],
      totalPages: json["totalPages"],
      hasNext: json["hasNext"],
    );
  }
}