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
  });

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    return TenantModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      permanentAddress: json['permanentAddress'] as String?,
      propertyName: json['propertyName'] as String? ?? json['property']?['name'] as String?,
      unitNumber: json['unitNumber'] as String? ?? json['unit']?['unitNumber'] as String?,
      propertyLocation: json['propertyLocation'] as String? ?? json['property']?['location'] as String?,
      leaseStart: json['leaseStart'] as String?,
      leaseEnd: json['leaseEnd'] as String?,
      agentName: json['agentName'] as String? ?? json['agent']?['fullName'] as String?,
      rentCycle: json['rentCycle'] as String?,
      grossMonthlyRent: (json['grossMonthlyRent'] as num?)?.toDouble(),
      deposit: (json['deposit'] as num?)?.toDouble(),
      yearlyIncrementPercent: (json['yearlyIncrementPercent'] as num?)?.toDouble(),
      currentRent: (json['currentRent'] as num?)?.toDouble(),
      totalPaid: (json['totalPaid'] as num?)?.toDouble(),
      totalPending: (json['totalPending'] as num?)?.toDouble(),
      status: json['status'] as String?,
      sharingToken: json['sharingToken'] as String?,
    );
  }

  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.substring(0, fullName.length >= 2 ? 2 : fullName.length).toUpperCase();
  }

  String get formattedCurrentRent {
    if (currentRent == null) return 'N/A';
    return 'Rs. ${_formatNumber(currentRent!)}';
  }

  String get formattedTotalPaid {
    if (totalPaid == null) return 'Rs. 0';
    return 'Rs. ${_formatNumber(totalPaid!)}';
  }

  String get formattedTotalPending {
    if (totalPending == null) return 'Rs. 0';
    return 'Rs. ${_formatNumber(totalPending!)}';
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
    final formatted = number.toStringAsFixed(0);
    final result = StringBuffer();
    int count = 0;
    for (int i = formatted.length - 1; i >= 0; i--) {
      result.write(formatted[i]);
      count++;
      if (count == 3 && i > 0) {
        result.write(',');
      } else if (count > 3 && (count - 3) % 2 == 0 && i > 0) {
        result.write(',');
      }
    }
    return result.toString().split('').reversed.join();
  }
}
