import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure token storage using flutter_secure_storage (encrypted).
class TokenStorage {
  static const _storage = FlutterSecureStorage();
  static const _accessTokenKey = 'gharsacho_access_token';
  static const _refreshTokenKey = 'gharsacho_refresh_token';
  static const _userDataKey = 'gharsacho_user_data';

  /// Save both access and refresh tokens after login.
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  /// Get the stored access token.
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessTokenKey);
  }

  /// Get the stored refresh token.
  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  /// Save serialized user data (JSON string).
  static Future<void> saveUserData(String userDataJson) async {
    await _storage.write(key: _userDataKey, value: userDataJson);
  }

  /// Get stored user data JSON string.
  static Future<String?> getUserData() async {
    return await _storage.read(key: _userDataKey);
  }

  /// Clear all stored data (on logout).
  static Future<void> clearAll() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _userDataKey);
  }

  /// Check if user has a stored access token (for auto-login check).
  static Future<bool> hasToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
