import 'user_model.dart';

/// Login response wrapper matching POST /api/v1/auth/login.
class LoginResponse {
  final String token;
  final String refreshToken;
  final UserModel user;

  LoginResponse({
    required this.token,
    required this.refreshToken,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      token: json['token'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>? ?? {}),
    );
  }
}

/// Signup response wrapper matching POST /api/v1/auth/signup.
class SignupResponse {
  final String userId;
  final String email;
  final String role;

  SignupResponse({
    required this.userId,
    required this.email,
    required this.role,
  });

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(
      userId: json['userId'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? '',
    );
  }
}
