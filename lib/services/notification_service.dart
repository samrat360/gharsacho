  import '../core/api_client.dart';
import '../core/api_config.dart';
import '../core/api_response.dart';
import '../models/notification_model.dart';

/// Service for Notifications Module (§10).
class NotificationService {
  static final ApiClient _client = ApiClient();

  /// GET /api/v1/notifications/me (paginated)
  static Future<PaginatedResponse<NotificationModel>> getNotifications({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final params = ApiClient.paginationParams(page: page, limit: limit, search: search);
    final response = await _client.get(ApiConfig.notifications, queryParams: params);
    return PaginatedResponse.fromJson(response, NotificationModel.fromJson);
  }

  /// PATCH /api/v1/notifications/mark-all-read
  static Future<String> markAllRead() async {
    final response = await _client.patch(ApiConfig.markAllNotificationsRead);
    return response['message'] as String? ?? 'All notifications marked as read.';
  }

  /// PATCH /api/v1/notifications/:id/read
  static Future<String> markRead(String id) async {
    final response = await _client.patch(ApiConfig.markNotificationRead(id));
    return response['message'] as String? ?? 'Notification marked as read.';
  }

  /// DELETE /api/v1/notifications/clear-all
  static Future<String> clearAll() async {
    final response = await _client.delete(ApiConfig.clearAllNotifications);
    return response['message'] as String? ?? 'All notifications cleared.';
  }

  /// DELETE /api/v1/notifications/:id
  static Future<String> deleteNotification(String id) async {
    final response = await _client.delete(ApiConfig.deleteNotification(id));
    return response['message'] as String? ?? 'Notification deleted.';
  }
}
