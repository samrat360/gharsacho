/// Notification model matching /api/v1/notifications/me responses.
class NotificationModel {
  final String id;
  final String? title;
  final String? message;
  final String? type;
  final bool isRead;
  final String? createdAt;

  NotificationModel({
    required this.id,
    this.title,
    this.message,
    this.type,
    this.isRead = false,
    this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      title: json['title'] as String?,
      message: json['message'] as String?,
      type: json['type'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: json['createdAt'] as String?,
    );
  }

  String get formattedDate {
    if (createdAt == null) return '';
    try {
      final date = DateTime.parse(createdAt!);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final hour = date.hour > 12 ? date.hour - 12 : date.hour;
      final amPm = date.hour >= 12 ? 'PM' : 'AM';
      final minute = date.minute.toString().padLeft(2, '0');
      return '${months[date.month - 1]} ${date.day}, $hour:$minute $amPm';
    } catch (_) {
      return createdAt!;
    }
  }

  String get typeLabel => type?.toUpperCase() ?? 'SYSTEM';
}
