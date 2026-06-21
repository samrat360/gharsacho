import '../core/api_client.dart';
import '../core/api_config.dart';
import '../models/dashboard_stats_model.dart';

/// Service for Landlords Module (§2).
class LandlordService {
  static final ApiClient _client = ApiClient();

  /// GET /api/v1/landlord/dashboard-stats
  static Future<DashboardStats> getDashboardStats() async {
    final response = await _client.get(ApiConfig.landlordDashboardStats);
    final data = response['data'] as Map<String, dynamic>;
    return DashboardStats.fromJson(data);
  }

  /// PATCH /api/v1/landlord/change-password
  static Future<String> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final response = await _client.patch(
      ApiConfig.landlordChangePassword,
      body: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
    return response['message'] as String? ?? 'Password changed successfully.';
  }

  /// PUT /api/v1/landlord/profile
  static Future<String> updateProfile({
    required String fullName,
    required String email,
    required String phoneNumber,
    required String address,
  }) async {
    final response = await _client.put(
      ApiConfig.landlordProfile,
      body: {
        'fullName': fullName,
        'email': email,
        'phoneNumber': phoneNumber,
        'address': address,
      },
    );
    return response['message'] as String? ?? 'Profile updated successfully.';
  }

  /// PUT /api/v1/landlord/banking (with optional QR image upload)
  static Future<Map<String, dynamic>> updateBanking({
    required String bankName,
    required String bankAccountNo,
    required String bankAccountName,
    String? mobileQrFilePath,
  }) async {
    if (mobileQrFilePath != null) {
      return await _client.uploadMultipart(
        ApiConfig.landlordBanking,
        method: 'PUT',
        fields: {
          'bankName': bankName,
          'bankAccountNo': bankAccountNo,
          'bankAccountName': bankAccountName,
        },
        files: {
          'mobileQr': mobileQrFilePath,
        },
      );
    } else {
      return await _client.put(
        ApiConfig.landlordBanking,
        body: {
          'bankName': bankName,
          'bankAccountNo': bankAccountNo,
          'bankAccountName': bankAccountName,
        },
      );
    }
  }

  /// POST /api/v1/landlord/delete-account
  static Future<String> deleteAccount({
    required String password,
  }) async {
    final response = await _client.post(
      ApiConfig.landlordDeleteAccount,
      body: {'password': password},
    );
    return response['message'] as String? ?? 'Account deactivated successfully.';
  }
}
