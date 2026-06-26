import '../core/api_client.dart';
import '../core/api_config.dart';
import '../core/api_response.dart';
import '../models/partnership_model.dart';

/// Service for Partnerships Module (§8).
class PartnershipService {
  static final ApiClient _client = ApiClient();

  /// GET /api/v1/partnerships/landlords (paginated)
  static Future<PaginatedResponse<PartnershipRequestModel>> getLandlordRequests({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final params = ApiClient.paginationParams(page: page, limit: limit, search: search);
    final response = await _client.get(ApiConfig.landlordPartnerships, queryParams: params);
    return PaginatedResponse.fromJson(response, PartnershipRequestModel.fromJson);
  }

  /// GET /api/v1/

  /// PATCH /api/v1/partnerships/landlords/:id (approve/reject)
  static Future<String> updateStatus(String id, {
    required String status,
    String? notes,
  }) async {
    final body = <String, dynamic>{'status': status};
    if (notes != null) body['notes'] = notes;
    final response = await _client.patch(
      ApiConfig.updatePartnershipStatus(id),
      body: body,
    );
    return response['message'] as String? ?? 'Partnership status updated.';
  }

  /// DELETE /api/v1/partnerships/landlords/:id
  static Future<String> deleteRequest(String id) async {
    final response = await _client.delete(ApiConfig.deleteLandlordPartnership(id));
    return response['message'] as String? ?? 'Partnership request deleted.';
  }
}
