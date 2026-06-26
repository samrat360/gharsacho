import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure token storage using flutter_secure_storage (encrypted).
class TokenStorage {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const _accessTokenKey = 'gharsacho_access_token';
  static const _refreshTokenKey = 'gharsacho_refresh_token';
  static const _userDataKey = 'gharsacho_user_data';

  /// Save both access and refresh tokens after login.
  static Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    try {
      await _storage.write(key: _accessTokenKey, value: accessToken);
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    } catch (_) {}
  }

  /// Get the stored access token.
  static Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: _accessTokenKey);
    } catch (_) {
      // If secure storage crashes (e.g. keystore corrupted), clear it
      await clearAll();
      return null;
    }
  }

  /// Get the stored refresh token.
  static Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _refreshTokenKey);
    } catch (_) {
      return null;
    }
  }

  /// Save serialized user data (JSON string).
  static Future<void> saveUserData(String userDataJson) async {
    try {
      await _storage.write(key: _userDataKey, value: userDataJson);
    } catch (_) {}
  }

  /// Get stored user data JSON string.
  static Future<String?> getUserData() async {
    try {
      return await _storage.read(key: _userDataKey);
    } catch (_) {
      return null;
    }
  }

  /// Clear all stored data (on logout).
  static Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
    } catch (_) {}
  }

  /// Check if user has a stored access token (for auto-login check).
  static Future<bool> hasToken() async {
    try {
      final token = await getAccessToken();
      return token != null && token.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}
