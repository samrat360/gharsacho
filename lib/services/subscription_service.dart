import '../core/api_client.dart';
import '../core/api_config.dart';
import '../models/subscription_model.dart';

/// Service for Subscriptions Module (§11).
class SubscriptionService {
  static final ApiClient _client = ApiClient();

  /// Safely extracts a List from any API response shape:
  ///   - rawData is already a List → return it
  ///   - rawData is a Map → look for known list keys (items, plans, history, subscriptions)
  ///   - anything else → return []
  static List<dynamic> _extractList(dynamic rawData) {
    if (rawData is List) return rawData;
    if (rawData is Map<String, dynamic>) {
      for (final key in ['items', 'plans', 'history', 'subscriptions', 'data']) {
        final val = rawData[key];
        if (val is List) return val;
      }
    }
    return [];
  }

  /// GET /api/v1/subscriptions/plans
  static Future<List<SubscriptionPlanModel>> getPlans() async {
    final response = await _client.get(ApiConfig.subscriptionPlans);
    final data = _extractList(response['data']);
    return data.map((e) => SubscriptionPlanModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// POST /api/v1/subscriptions/request (with receipt upload)
  static Future<Map<String, dynamic>> requestSubscription({
    required String planId,
    required String paymentMethod,
    String? transactionId,
    String? receiptFilePath,
  }) async {
    final fields = <String, String>{
      'planId': planId,
      'paymentMethod': paymentMethod,
    };
    if (transactionId != null) fields['transactionId'] = transactionId;

    if (receiptFilePath != null) {
      return await _client.uploadMultipart(
        ApiConfig.subscriptionRequest,
        fields: fields,
        files: {'receipt': receiptFilePath},
      );
    } else {
      return await _client.post(ApiConfig.subscriptionRequest, body: fields);
    }
  }

  /// POST /api/v1/subscriptions/queue (with receipt upload)
  static Future<Map<String, dynamic>> queueSubscription({
    required String planId,
    required String paymentMethod,
    String? transactionId,
    String? receiptFilePath,
  }) async {
    final fields = <String, String>{
      'planId': planId,
      'paymentMethod': paymentMethod,
    };
    if (transactionId != null) fields['transactionId'] = transactionId;

    if (receiptFilePath != null) {
      return await _client.uploadMultipart(
        ApiConfig.subscriptionQueue,
        fields: fields,
        files: {'receipt': receiptFilePath},
      );
    } else {
      return await _client.post(ApiConfig.subscriptionQueue, body: fields);
    }
  }

  /// GET /api/v1/subscriptions/my-status
  static Future<SubscriptionStatusModel> getMyStatus() async {
    final response = await _client.get(ApiConfig.subscriptionMyStatus);
    // data may itself be a Map or wrapped inside one
    final raw = response['data'];
    final Map<String, dynamic> data = raw is Map<String, dynamic>
        ? raw
        : <String, dynamic>{};
    return SubscriptionStatusModel.fromJson(data);
  }

  /// GET /api/v1/subscriptions/my-history
  static Future<List<SubscriptionHistoryModel>> getMyHistory() async {
    final response = await _client.get(ApiConfig.subscriptionMyHistory);
    final data = _extractList(response['data']);
    return data.map((e) => SubscriptionHistoryModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /api/v1/subscriptions/payment-settings
  static Future<Map<String, dynamic>> getPaymentSettings() async {
    return await _client.get(ApiConfig.subscriptionPaymentSettings);
  }

  /// DELETE /api/v1/subscriptions/cancel-queued
  static Future<String> cancelQueued() async {
    final response = await _client.delete(ApiConfig.subscriptionCancelQueued);
    return response['message'] as String? ?? 'Queued subscription cancelled.';
  }
}
