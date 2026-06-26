

import '../core/api_client.dart';
import '../core/api_config.dart';
import '../core/api_response.dart';
import '../models/tenant_model.dart';
import '../models/property_model.dart';

/// Service for Tenants Module (§5).
class TenantService {
  static final ApiClient _client = ApiClient();

  /// GET /api/v1/tenants (paginated)
  static Future<PaginatedResponse<TenantModel>> getTenants({
    int page = 1,
    int limit = 20,
    String? search,
  }) async {
    final params = ApiClient.paginationParams(page: page, limit: limit, search: search);
    final response = await _client.get(ApiConfig.tenants, queryParams: params);
    return PaginatedResponse.fromJson(response, TenantModel.fromJson);
  }

  /// POST /api/v1/tenants (multipart with file uploads)
  static Future<Map<String, dynamic>> registerTenant({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String permanentAddress,
    required String unitId,
    required String leaseStart,
    required String leaseEnd,
    required String rentCycle,
    required double grossMonthlyRent,
    required double deposit,
    double yearlyIncrementPercent = 0,
    String rentDueDateType = 'AD',
    int rentDueDay = 1,
    String? agreementFilePath,
    String? identificationFilePath,
  }) async {
    final fields = <String, String>{
      'fullName': fullName,
      'email': email,
      'phoneNumber': phoneNumber,
      'permanentAddress': permanentAddress,
      'unitId': unitId,
      'leaseStart': leaseStart,
      'leaseEnd': leaseEnd,
      'rentCycle': rentCycle,
      'grossMonthlyRent': grossMonthlyRent.toString(),
      'deposit': deposit.toString(),
      'yearlyIncrementPercent': yearlyIncrementPercent.toString(),
      'rentDueDateType': rentDueDateType,
      'rentDueDay': rentDueDay.toString(),
    };

    final files = <String, String>{};
    if (agreementFilePath != null) files['agreementFile'] = agreementFilePath;
    if (identificationFilePath != null) files['identificationFile'] = identificationFilePath;

    if (files.isNotEmpty) {
      return await _client.uploadMultipart(
        ApiConfig.tenants,
        fields: fields,
        files: files,
      );
    } else {
      // Convert fields to proper body
      return await _client.post(ApiConfig.tenants, body: {
        ...fields,
        'grossMonthlyRent': grossMonthlyRent,
        'deposit': deposit,
        'yearlyIncrementPercent': yearlyIncrementPercent,
        'rentDueDay': rentDueDay,
      });
    }
  }

  /// GET /api/v1/tenants/available-units
  static Future<List<UnitModel>> getAvailableUnits() async {
    final response = await _client.get(ApiConfig.availableUnits);
    final data = response['data'] as List<dynamic>? ?? [];
    return data.map((e) => UnitModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /api/v1/tenants/:id
  static Future<TenantModel> getTenantDetails(String id) async {
    final response = await _client.get(ApiConfig.tenantById(id));
    final data = response['data'] as Map<String, dynamic>;
    return TenantModel.fromJson(data);
  }


  /// DELETE /api/v1/tenants/:id
  static Future<String> removeTenant(String id) async {
    final response = await _client.delete(ApiConfig.tenantById(id));
    return response['message'] as String? ?? 'Tenant removed.';
  }

  /// POST /api/v1/tenants/:id/share-token (generate/regenerate)
  static Future<String> regenerateSharingToken(String id) async {
    final response = await _client.post(ApiConfig.tenantShareToken(id));
    return response['data']?['sharingToken'] as String?
        ?? response['data']?['token'] as String?
        ?? response['token'] as String?
        ?? '';
  }

  /// DELETE /api/v1/tenants/:id/share-token (revoke)
  static Future<String> revokeSharingToken(String id) async {
    final response = await _client.delete(ApiConfig.tenantShareToken(id));
    return response['message'] as String? ?? 'Sharing link revoked.';
  }
}
