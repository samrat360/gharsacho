/// Tenant model matching /api/v1/tenants responses.
class TenantModel {
  final String id;
  final String fullName;
  final String? email;
  final String? phoneNumber;
  final String? permanentAddress;
  final String? propertyName;
  final String? unitNumber;
  final String? propertyLocation;
  final String? leaseStart;
  final String? leaseEnd;
  final String? agentName;
  final String? rentCycle;
  final double? grossMonthlyRent;
  final double? deposit;
  final double? yearlyIncrementPercent;
  final double? currentRent;
  final double? totalPaid;
  final double? totalPending;
  final String? status;
  final String? sharingToken;
  final String? floor;
  final double? areaSqFt;
  final String? unitType;
  final String? identificationFileUrl;
  final String? identificationFileName;
  final String? identificationUploadedAt;
  final String? agreementFileUrl;
  final String? agreementFileName;
  final String? agreementUploadedAt;

  TenantModel({
    required this.id,
    required this.fullName,
    this.email,
    this.phoneNumber,
    this.permanentAddress,
    this.propertyName,
    this.unitNumber,
    this.propertyLocation,
    this.leaseStart,
    this.leaseEnd,
    this.agentName,
    this.rentCycle,
    this.grossMonthlyRent,
    this.deposit,
    this.yearlyIncrementPercent,
    this.currentRent,
    this.totalPaid,
    this.totalPending,
    this.status,
    this.sharingToken,
    this.floor,
    this.areaSqFt,
    this.unitType,
    this.identificationFileUrl,
    this.identificationFileName,
    this.identificationUploadedAt,
    this.agreementFileUrl,
    this.agreementFileName,
    this.agreementUploadedAt,
  });

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    // The API may return data in different shapes:
    // 1. Flat: { fullName, email, lease: {...}, ... }  (list endpoint)
    // 2. Wrapped: { tenant: { user: { profile: {...} }, ... }, lease: {...}, ... }  (detail endpoint)
    final tenantMap = json['tenant'] as Map<String, dynamic>? ?? {};
    // Merge: tenantMap first, then json — but skip null values in json
    // so inner tenant fields aren't overwritten by missing outer keys.
    final root = <String, dynamic>{};
    tenantMap.forEach((k, v) { if (v != null) root[k] = v; });
    json.forEach((k, v) { if (v != null) root[k] = v; });

    final userMap = tenantMap['user'] as Map<String, dynamic>?
        ?? root['user'] as Map<String, dynamic>?
        ?? {};
    final profileMap = userMap['profile'] as Map<String, dynamic>?
        ?? root['profile'] as Map<String, dynamic>?
        ?? tenantMap['profile'] as Map<String, dynamic>?
        ?? {};
    final leaseMap = root['lease'] as Map<String, dynamic>?
        ?? root['activeLease'] as Map<String, dynamic>?
        ?? tenantMap['lease'] as Map<String, dynamic>?
        ?? tenantMap['activeLease'] as Map<String, dynamic>?
        ?? {};
    final paymentMap = root['paymentSummary'] as Map<String, dynamic>?
        ?? tenantMap['paymentSummary'] as Map<String, dynamic>?
        ?? {};
    final propertyMap = root['property'] as Map<String, dynamic>?
        ?? tenantMap['property'] as Map<String, dynamic>?
        ?? leaseMap['property'] as Map<String, dynamic>?
        ?? {};
    final unitMap = root['unit'] as Map<String, dynamic>?
        ?? tenantMap['unit'] as Map<String, dynamic>?
        ?? leaseMap['unit'] as Map<String, dynamic>?
        ?? {};
    final agentMap = root['agent'] as Map<String, dynamic>?
        ?? tenantMap['agent'] as Map<String, dynamic>?
        ?? unitMap['agent'] as Map<String, dynamic>?
        ?? {};

    // Parse document/file info
    final identDoc = root['identificationFile'] as Map<String, dynamic>?
        ?? tenantMap['identificationFile'] as Map<String, dynamic>?
        ?? {};
    final agreeDoc = root['agreementFile'] as Map<String, dynamic>?
        ?? leaseMap['agreementFile'] as Map<String, dynamic>?
        ?? tenantMap['agreementFile'] as Map<String, dynamic>?
        ?? {};

    return TenantModel(
      id: root['id'] as String?
          ?? root['_id'] as String?
          ?? root['tenantId'] as String?
          ?? tenantMap['id'] as String?
          ?? tenantMap['_id'] as String?
          ?? userMap['id'] as String?
          ?? userMap['_id'] as String?
          ?? '',
      fullName: root['fullName'] as String?
          ?? profileMap['fullName'] as String?
          ?? userMap['fullName'] as String?
          ?? tenantMap['fullName'] as String?
          ?? root['tenantName'] as String?
          ?? root['name'] as String?
          ?? 'Unknown Tenant',
      email: root['email'] as String?
          ?? profileMap['email'] as String?
          ?? userMap['email'] as String?
          ?? root['tenantEmail'] as String?,
      phoneNumber: root['phoneNumber'] as String?
          ?? profileMap['phoneNumber'] as String?
          ?? userMap['phoneNumber'] as String?
          ?? root['tenantPhone'] as String?,
      permanentAddress: root['permanentAddress'] as String?
          ?? profileMap['address'] as String?
          ?? profileMap['permanentAddress'] as String?
          ?? userMap['address'] as String?
          ?? root['tenantAddress'] as String?,
      propertyName: root['propertyName'] as String?
          ?? propertyMap['name'] as String?
          ?? propertyMap['propertyName'] as String?
          ?? leaseMap['propertyName'] as String?
          ?? unitMap['propertyName'] as String?,
      unitNumber: root['unitNumber'] as String?
          ?? unitMap['unitNumber'] as String?
          ?? leaseMap['unitNumber'] as String?,
      propertyLocation: root['propertyLocation'] as String?
          ?? propertyMap['location'] as String?
          ?? propertyMap['address'] as String?,
      leaseStart: root['leaseStart'] as String?
          ?? leaseMap['leaseStart'] as String?
          ?? leaseMap['startDate'] as String?,
      leaseEnd: root['leaseEnd'] as String?
          ?? leaseMap['leaseEnd'] as String?
          ?? leaseMap['endDate'] as String?,
      agentName: root['agentName'] as String?
          ?? agentMap['fullName'] as String?
          ?? (agentMap['profile'] as Map?)?['fullName'] as String?,
      rentCycle: root['rentCycle'] as String?
          ?? leaseMap['rentCycle'] as String?,
      grossMonthlyRent: (root['grossMonthlyRent'] as num?)?.toDouble()
          ?? (leaseMap['grossMonthlyRent'] as num?)?.toDouble()
          ?? (leaseMap['monthlyRent'] as num?)?.toDouble(),
      deposit: (root['deposit'] as num?)?.toDouble()
          ?? (leaseMap['deposit'] as num?)?.toDouble()
          ?? (leaseMap['securityDeposit'] as num?)?.toDouble(),
      yearlyIncrementPercent: (root['yearlyIncrementPercent'] as num?)?.toDouble()
          ?? (leaseMap['yearlyIncrementPercent'] as num?)?.toDouble(),
      currentRent: (root['currentRent'] as num?)?.toDouble()
          ?? (leaseMap['currentRent'] as num?)?.toDouble(),
      totalPaid: (root['totalPaid'] as num?)?.toDouble()
          ?? (paymentMap['totalPaid'] as num?)?.toDouble()
          ?? (paymentMap['paid'] as num?)?.toDouble(),
      totalPending: (root['totalPending'] as num?)?.toDouble()
          ?? (paymentMap['totalPending'] as num?)?.toDouble()
          ?? (paymentMap['pendingDues'] as num?)?.toDouble(),
      status: root['status'] as String?
          ?? leaseMap['status'] as String?,
      sharingToken: root['sharingToken'] as String?,
      floor: root['floor'] as String?
          ?? unitMap['floor'] as String?,
      areaSqFt: (root['areaSqFt'] as num?)?.toDouble()
          ?? (unitMap['areaSqFt'] as num?)?.toDouble(),
      unitType: root['unitType'] as String?
          ?? root['propertyType'] as String?
          ?? propertyMap['unitType'] as String?
          ?? propertyMap['propertyType'] as String?
          ?? propertyMap['type'] as String?
          ?? leaseMap['unitType'] as String?
          ?? leaseMap['propertyType'] as String?,
      identificationFileUrl: root['identificationFileUrl'] as String?
          ?? identDoc['url'] as String?
          ?? identDoc['fileUrl'] as String?
          ?? identDoc['path'] as String?,
      identificationFileName: root['identificationFileName'] as String?
          ?? identDoc['fileName'] as String?
          ?? identDoc['name'] as String?
          ?? identDoc['originalName'] as String?,
      identificationUploadedAt: identDoc['uploadedAt'] as String?
          ?? identDoc['createdAt'] as String?,
      agreementFileUrl: root['agreementFileUrl'] as String?
          ?? agreeDoc['url'] as String?
          ?? agreeDoc['fileUrl'] as String?
          ?? agreeDoc['path'] as String?,
      agreementFileName: root['agreementFileName'] as String?
          ?? agreeDoc['fileName'] as String?
          ?? agreeDoc['name'] as String?
          ?? agreeDoc['originalName'] as String?,
      agreementUploadedAt: agreeDoc['uploadedAt'] as String?
          ?? agreeDoc['createdAt'] as String?,
    );
  }

  String get initials {
    if (fullName.isEmpty || fullName == 'Unknown Tenant') return 'UT';
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.substring(0, fullName.length >= 2 ? 2 : fullName.length).toUpperCase();
  }

  String get formattedCurrentRent {
    if (currentRent == null && grossMonthlyRent == null) return 'N/A';
    return 'Rs. ${_formatNumber(currentRent ?? grossMonthlyRent ?? 0)}';
  }

  String get formattedTotalPaid {
    if (totalPaid == null) return 'Rs. 0';
    return 'Rs. ${_formatNumber(totalPaid!)}';
  }

  String get formattedTotalPending {
    if (totalPending == null) return 'Rs. 0';
    return 'Rs. ${_formatNumber(totalPending!)}';
  }

  /// Total rent payable = paid + pending (or grossMonthlyRent as fallback).
  String get formattedTotalRentPayable {
    final paid = totalPaid ?? 0;
    final pending = totalPending ?? 0;
    final total = paid + pending;
    if (total == 0 && grossMonthlyRent != null) {
      return 'Rs. ${_formatNumber(grossMonthlyRent!)}';
    }
    return 'Rs. ${_formatNumber(total)}';
  }

  double get leaseProgress {
    if (leaseStart == null || leaseEnd == null) return 0;
    try {
      final start = DateTime.parse(leaseStart!);
      final end = DateTime.parse(leaseEnd!);
      final now = DateTime.now();
      final total = end.difference(start).inDays;
      final elapsed = now.difference(start).inDays;
      if (total <= 0) return 0;
      return (elapsed / total).clamp(0.0, 1.0);
    } catch (_) {
      return 0;
    }
  }

  double get paymentProgress {
    if (totalPaid == null || totalPending == null) return 0;
    final total = (totalPaid ?? 0) + (totalPending ?? 0);
    if (total <= 0) return 0;
    return ((totalPaid ?? 0) / total).clamp(0.0, 1.0);
  }

  String get leasePeriodFormatted {
    if (leaseStart == null || leaseEnd == null) return 'N/A';
    return '${_formatDate(leaseStart!)} ➔ ${_formatDate(leaseEnd!)}';
  }

  String get leaseDuration {
    if (leaseStart == null || leaseEnd == null) return '';
    try {
      final start = DateTime.parse(leaseStart!);
      final end = DateTime.parse(leaseEnd!);
      final years = (end.difference(start).inDays / 365).round();
      return '$years year${years != 1 ? 's' : ''}';
    } catch (_) {
      return '';
    }
  }

  static String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  static String _formatNumber(double number) {
    final parts = number.toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final result = StringBuffer();
    int count = 0;
    for (int i = intPart.length - 1; i >= 0; i--) {
      result.write(intPart[i]);
      count++;
      if (count == 3 && i > 0) {
        result.write(',');
      } else if (count > 3 && (count - 3) % 2 == 0 && i > 0) {
        result.write(',');
      }
    }
    final formattedInt = result.toString().split('').reversed.join();
    return '$formattedInt.$decPart';
  }
}
