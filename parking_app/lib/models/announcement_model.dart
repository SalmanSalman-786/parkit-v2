class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final DateTime createdAt;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json["id"],
      title: json["title"],
      message: json["message"],
      createdAt: DateTime.parse(json["createdAt"]),
    );
  }
}