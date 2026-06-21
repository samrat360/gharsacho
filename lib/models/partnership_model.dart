/// Partnership request model matching /api/v1/partnerships responses.
class PartnershipRequestModel {
  final String id;
  final String? agentName;
  final String? agentEmail;
  final String? tenantName;
  final String? tenantPhone;
  final String? tenantEmail;
  final String? tenantAddress;
  final String? propertyName;
  final String? unitNumber;
  final String? proposedMoveIn;
  final double? monthlyRent;
  final String? notes;
  final String? status;
  final String? tenantIdentificationFileUrl;
  final String? createdAt;

  PartnershipRequestModel({
    required this.id,
    this.agentName,
    this.agentEmail,
    this.tenantName,
    this.tenantPhone,
    this.tenantEmail,
    this.tenantAddress,
    this.propertyName,
    this.unitNumber,
    this.proposedMoveIn,
    this.monthlyRent,
    this.notes,
    this.status,
    this.tenantIdentificationFileUrl,
    this.createdAt,
  });

  factory PartnershipRequestModel.fromJson(Map<String, dynamic> json) {
    return PartnershipRequestModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      agentName: json['agentName'] as String? ?? json['agent']?['fullName'] as String?,
      agentEmail: json['agentEmail'] as String? ?? json['agent']?['email'] as String?,
      tenantName: json['tenantName'] as String?,
      tenantPhone: json['tenantPhone'] as String?,
      tenantEmail: json['tenantEmail'] as String?,
      tenantAddress: json['tenantAddress'] as String?,
      propertyName: json['propertyName'] as String? ?? json['property']?['name'] as String?,
      unitNumber: json['unitNumber'] as String? ?? json['unit']?['unitNumber'] as String?,
      proposedMoveIn: json['proposedMoveIn'] as String?,
      monthlyRent: (json['monthlyRent'] as num?)?.toDouble(),
      notes: json['notes'] as String?,
      status: json['status'] as String?,
      tenantIdentificationFileUrl: json['tenantIdentificationFileUrl'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  String get statusLabel => status?.toUpperCase() ?? 'PENDING';
  bool get isPending => status?.toUpperCase() == 'PENDING';
  bool get isApproved => status?.toUpperCase() == 'APPROVED';
  bool get isRejected => status?.toUpperCase() == 'REJECTED';
}
