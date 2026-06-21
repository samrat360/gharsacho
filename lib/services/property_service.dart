import '../core/api_client.dart';
import '../core/api_config.dart';
import '../core/api_response.dart';
import '../models/property_model.dart';

/// Service for Properties Module (§4).
class PropertyService {
  static final ApiClient _client = ApiClient();

  /// POST /api/v1/properties
  static Future<PropertyModel> createProperty({
    required String name,
    required String location,
    String? description,
    String unitType = 'APARTMENTAL',
    String rentDueDateType = 'AD',
    int rentDueDay = 5,
    bool vatEnabled = false,
    double? vatRate,
    String? vatTreatment,
    List<Map<String, dynamic>> units = const [],
  }) async {
    final response = await _client.post(
      ApiConfig.properties,
      body: {
        'name': name,
        'location': location,
        'description': description,
        'unitType': unitType,
        'rentDueDateType': rentDueDateType,
        'rentDueDay': rentDueDay,
        'vatEnabled': vatEnabled,
        'vatRate': vatRate,
        'vatTreatment': vatTreatment,
        'units': units,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return PropertyModel.fromJson(data);
  }

  /// GET /api/v1/properties (paginated)
  static Future<PaginatedResponse<PropertyModel>> getMyProperties({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final params = ApiClient.paginationParams(
      page: page,
      limit: limit,
      search: search,
    );
    final response = await _client.get(ApiConfig.properties, queryParams: params);
    return PaginatedResponse.fromJson(response, PropertyModel.fromJson);
  }

  /// GET /api/v1/properties/:id
  static Future<PropertyModel> getPropertyById(String id) async {
    final response = await _client.get(ApiConfig.propertyById(id));
    final data = response['data'] as Map<String, dynamic>;
    return PropertyModel.fromJson(data);
  }

  /// PATCH /api/v1/properties/:id
  static Future<String> updateProperty(String id, Map<String, dynamic> updates) async {
    final response = await _client.patch(ApiConfig.propertyById(id), body: updates);
    return response['message'] as String? ?? 'Property updated.';
  }

  /// DELETE /api/v1/properties/:id
  static Future<String> deleteProperty(String id) async {
    final response = await _client.delete(ApiConfig.propertyById(id));
    return response['message'] as String? ?? 'Property deleted.';
  }

  /// PATCH /api/v1/properties/units/:unitId/assign-agent
  static Future<String> assignAgent(String unitId, String agentId) async {
    final response = await _client.patch(
      ApiConfig.assignAgentToUnit(unitId),
      body: {'agentId': agentId},
    );
    return response['message'] as String? ?? 'Agent assigned.';
  }
}
