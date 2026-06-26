import '../core/api_client.dart';
import '../core/api_config.dart';
import '../core/api_response.dart';
import '../models/contract_model.dart';

/// Service for Lease Contracts Module (§7).
class ContractService {
  static final ApiClient _client = ApiClient();

  /// POST /api/v1/contracts/landlords
  static Future<Map<String, dynamic>> createContract(Map<String, dynamic> data) async {
    return await _client.post(ApiConfig.landlordContracts, body: data);
  }

  /// GET /api/v1/contracts/landlords (paginated)
  static Future<PaginatedResponse<LeaseContractModel>> getLandlordContracts({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final params = ApiClient.paginationParams(page: page, limit: limit, search: search);
    final response = await _client.get(ApiConfig.landlordContracts, queryParams: params);
    return PaginatedResponse.fromJson(response, LeaseContractModel.fromJson);
  }

  /// PATCH /api/v1/contracts/landlords/:id/verify
  static Future<String> verifyContract(String id) async {
    final response = await _client.patch(ApiConfig.verifyContract(id));
    return response['message'] as String? ?? 'Contract verified.';
  }

  /// DELETE /api/v1/contracts/landlords/:id
  static Future<String> deleteLandlordContract(String id) async {
    final response = await _client.delete(ApiConfig.deleteLandlordContract(id));
    return response['message'] as String? ?? 'Contract deleted.';
  }
}

