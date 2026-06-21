/// Agent model matching /api/v1/agents responses.
class AgentModel {
  final String id;
  final String? fullName;
  final String? email;
  final String? phoneNumber;
  final String? address;
  final String? status;
  final String? createdAt;

  AgentModel({
    required this.id,
    this.fullName,
    this.email,
    this.phoneNumber,
    this.address,
    this.status,
    this.createdAt,
  });

  factory AgentModel.fromJson(Map<String, dynamic> json) {
    // Handle nested profile structure
    final profile = json['profile'] as Map<String, dynamic>?;
    return AgentModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? profile?['fullName'] as String?,
      email: json['email'] as String?,
      phoneNumber: json['phoneNumber'] as String? ?? profile?['phoneNumber'] as String?,
      address: json['address'] as String? ?? profile?['address'] as String?,
      status: json['status'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  String get initials {
    final name = fullName ?? 'NA';
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : name.length).toUpperCase();
  }
}
