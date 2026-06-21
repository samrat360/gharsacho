import 'dart:convert';
import '../core/api_client.dart';
import '../core/api_config.dart';
import '../core/token_storage.dart';
import '../models/user_model.dart';
import '../models/auth_response_model.dart';

/// Service for Authentication Module (§1).
class AuthService {
  static final ApiClient _client = ApiClient();

  /// POST /api/v1/auth/login
  static Future<LoginResponse> login({
    required String identifier,
    required String password,
  }) async {
    final response = await _client.post(
      ApiConfig.login,
      body: {
        'identifier': identifier,
        'password': password,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    final loginResponse = LoginResponse.fromJson(data);

    // Persist tokens and user data
    await TokenStorage.saveTokens(
      accessToken: loginResponse.token,
      refreshToken: loginResponse.refreshToken,
    );
    await TokenStorage.saveUserData(json.encode(loginResponse.user.toJson()));

    return loginResponse;
  }

  /// POST /api/v1/auth/signup
  static Future<SignupResponse> signup({
    required String email,
    required String password,
    required String fullName,
    required String username,
    required String phoneNumber,
    required String address,
    String role = 'LANDLORD',
  }) async {
    final response = await _client.post(
      ApiConfig.signup,
      body: {
        'email': email,
        'password': password,
        'fullName': fullName,
        'username': username,
        'phoneNumber': phoneNumber,
        'address': address,
        'role': role,
      },
    );
    final data = response['data'] as Map<String, dynamic>;
    return SignupResponse.fromJson(data);
  }

  /// GET /api/v1/auth/me
  static Future<UserModel> getMe() async {
    final response = await _client.get(ApiConfig.me);
    final data = response['data'] as Map<String, dynamic>;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);

    // Update stored user data
    await TokenStorage.saveUserData(json.encode(user.toJson()));
    return user;
  }

  /// POST /api/v1/auth/forgot-password/request-otp
  static Future<String> requestPasswordOtp({
    required String email,
    String role = 'LANDLORD',
  }) async {
    final response = await _client.post(
      ApiConfig.forgotPasswordRequestOtp,
      body: {
        'email': email,
        'role': role,
      },
    );
    return response['message'] as String? ?? 'OTP sent successfully.';
  }

  /// POST /api/v1/auth/forgot-password/verify-otp
  static Future<String> verifyPasswordOtp({
    required String email,
    required String otp,
  }) async {
    final response = await _client.post(
      ApiConfig.forgotPasswordVerifyOtp,
      body: {
        'email': email,
        'otp': otp,
      },
    );
    return response['message'] as String? ?? 'OTP verified.';
  }

  /// POST /api/v1/auth/forgot-password/reset
  static Future<String> resetPassword({
    required String email,
    required String newPassword,
    required String confirmPassword,
    String role = 'LANDLORD',
  }) async {
    final response = await _client.post(
      ApiConfig.forgotPasswordReset,
      body: {
        'email': email,
        'role': role,
        'newPassword': newPassword,
        'confirmPassword': confirmPassword,
      },
    );
    return response['message'] as String? ?? 'Password reset successfully.';
  }

  /// Logout — clear stored tokens.
  static Future<void> logout() async {
    await TokenStorage.clearAll();
  }

  /// Get cached user from local storage (no network call).
  static Future<UserModel?> getCachedUser() async {
    final userData = await TokenStorage.getUserData();
    if (userData == null) return null;
    try {
      final json = jsonDecode(userData) as Map<String, dynamic>;
      return UserModel.fromJson(json);
    } catch (_) {
      return null;
    }
  }
}
