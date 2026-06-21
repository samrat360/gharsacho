/// User model matching the /api/v1/auth/me response structure.
class UserModel {
  final String id;
  final String email;
  final String role;
  final bool isActive;
  final String? createdAt;
  final UserProfile? profile;
  final ActiveSubscription? activeSubscription;

  UserModel({
    required this.id,
    required this.email,
    required this.role,
    this.isActive = true,
    this.createdAt,
    this.profile,
    this.activeSubscription,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      role: json['role'] as String? ?? 'LANDLORD',
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] as String?,
      profile: json['profile'] != null
          ? UserProfile.fromJson(json['profile'] as Map<String, dynamic>)
          : null,
      activeSubscription: json['activeSubscription'] != null
          ? ActiveSubscription.fromJson(json['activeSubscription'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'isActive': isActive,
      'createdAt': createdAt,
      'profile': profile?.toJson(),
      'activeSubscription': activeSubscription?.toJson(),
    };
  }

  String get displayName => profile?.fullName ?? email.split('@').first;
  String get initials {
    final name = displayName;
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : name.length).toUpperCase();
  }
}

class UserProfile {
  final String? fullName;
  final String? phoneNumber;
  final String? address;
  final String? username;
  final String? bankName;
  final String? bankAccountNo;
  final String? bankAccountName;
  final String? mobileQrUrl;

  UserProfile({
    this.fullName,
    this.phoneNumber,
    this.address,
    this.username,
    this.bankName,
    this.bankAccountNo,
    this.bankAccountName,
    this.mobileQrUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      address: json['address'] as String?,
      username: json['username'] as String?,
      bankName: json['bankName'] as String?,
      bankAccountNo: json['bankAccountNo'] as String?,
      bankAccountName: json['bankAccountName'] as String?,
      mobileQrUrl: json['mobileQrUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'address': address,
      'username': username,
      'bankName': bankName,
      'bankAccountNo': bankAccountNo,
      'bankAccountName': bankAccountName,
      'mobileQrUrl': mobileQrUrl,
    };
  }
}

class ActiveSubscription {
  final String? id;
  final String? planName;
  final String? status;
  final String? startDate;
  final String? endDate;
  final int? daysRemaining;

  ActiveSubscription({
    this.id,
    this.planName,
    this.status,
    this.startDate,
    this.endDate,
    this.daysRemaining,
  });

  factory ActiveSubscription.fromJson(Map<String, dynamic> json) {
    return ActiveSubscription(
      id: json['id'] as String?,
      planName: json['planName'] as String?,
      status: json['status'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      daysRemaining: json['daysRemaining'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'planName': planName,
      'status': status,
      'startDate': startDate,
      'endDate': endDate,
      'daysRemaining': daysRemaining,
    };
  }
}
