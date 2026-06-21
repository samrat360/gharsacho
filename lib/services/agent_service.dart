import '../core/api_client.dart';
import '../core/api_config.dart';
import '../models/agent_model.dart';

/// Service for Agents Module (§3) + Commissions Module (§9).
class AgentService {
  static final ApiClient _client = ApiClient();

  /// GET /api/v1/agents
  static Future<List<AgentModel>> getAgents() async {
    final response = await _client.get(ApiConfig.agents);
    final data = response['data'] as List<dynamic>? ?? [];
    return data.map((e) => AgentModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /api/v1/commissions/landlords
  static Future<Map<String, dynamic>> getLandlordCommissions() async {
    return await _client.get(ApiConfig.landlordCommissions);
  }

  /// POST /api/v1/commissions/pay/:id (with receipt upload)
  static Future<Map<String, dynamic>> payCommission(String id, {
    String? receiptFilePath,
  }) async {
    if (receiptFilePath != null) {
      return await _client.uploadMultipart(
        ApiConfig.payCommission(id),
        files: {'receipt': receiptFilePath},
      );
    } else {
      return await _client.post(ApiConfig.payCommission(id));
    }
  }
}
