/// Lease contract model matching /api/v1/contracts responses.
class LeaseContractModel {
  final String id;
  final String? partnershipRequestId;
  final String? leaseStartDate;
  final String? leaseEndDate;
  final double? monthlyRent;
  final double? securityDeposit;
  final double? yearlyIncrementPercent;
  final String? paymentTerms;
  final String? rulesAndConditions;
  final String? additionalClauses;
  final String? status;
  final String? tenantName;
  final String? propertyName;
  final String? unitNumber;
  final String? agentName;
  final String? signedContractUrl;
  final String? createdAt;

  LeaseContractModel({
    required this.id,
    this.partnershipRequestId,
    this.leaseStartDate,
    this.leaseEndDate,
    this.monthlyRent,
    this.securityDeposit,
    this.yearlyIncrementPercent,
    this.paymentTerms,
    this.rulesAndConditions,
    this.additionalClauses,
    this.status,
    this.tenantName,
    this.propertyName,
    this.unitNumber,
    this.agentName,
    this.signedContractUrl,
    this.createdAt,
  });

  factory LeaseContractModel.fromJson(Map<String, dynamic> json) {
    return LeaseContractModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      partnershipRequestId: json['partnershipRequestId'] as String?,
      leaseStartDate: json['leaseStartDate'] as String?,
      leaseEndDate: json['leaseEndDate'] as String?,
      monthlyRent: (json['monthlyRent'] as num?)?.toDouble(),
      securityDeposit: (json['securityDeposit'] as num?)?.toDouble(),
      yearlyIncrementPercent: (json['yearlyIncrementPercent'] as num?)?.toDouble(),
      paymentTerms: json['paymentTerms'] as String?,
      rulesAndConditions: json['rulesAndConditions'] as String?,
      additionalClauses: json['additionalClauses'] as String?,
      status: json['status'] as String?,
      tenantName: json['tenantName'] as String? ?? json['tenant']?['fullName'] as String?,
      propertyName: json['propertyName'] as String? ?? json['property']?['name'] as String?,
      unitNumber: json['unitNumber'] as String? ?? json['unit']?['unitNumber'] as String?,
      agentName: json['agentName'] as String? ?? json['agent']?['fullName'] as String?,
      signedContractUrl: json['signedContractUrl'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'partnershipRequestId': partnershipRequestId,
      'leaseStartDate': leaseStartDate,
      'leaseEndDate': leaseEndDate,
      'monthlyRent': monthlyRent,
      'securityDeposit': securityDeposit,
      'yearlyIncrementPercent': yearlyIncrementPercent,
      'paymentTerms': paymentTerms,
      'rulesAndConditions': rulesAndConditions,
      'additionalClauses': additionalClauses,
    };
  }

  String get statusLabel => status?.toUpperCase() ?? 'DRAFT';
  bool get isPending =>
      status?.toUpperCase() == 'PENDING' ||
      status?.toUpperCase() == 'SUBMITTED FOR LANDLORD VERIFICATION';
  bool get isSubmittedForVerification =>
      status?.toUpperCase() == 'SUBMITTED FOR LANDLORD VERIFICATION';
  bool get isVerified =>
      status?.toUpperCase() == 'VERIFIED' ||
      status?.toUpperCase() == 'VERIFIED BY LANDLORD';
  bool get isSigned => status?.toUpperCase() == 'SIGNED';
  bool get isSentToAgent => status?.toUpperCase() == 'SENT TO AGENT';
  bool get isRejected =>
      status?.toUpperCase() == 'REJECTED' ||
      status?.toUpperCase() == 'REJECTED NEEDS REVISION';
}
