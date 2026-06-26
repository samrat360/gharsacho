/// Subscription models matching /api/v1/subscriptions responses.

class SubscriptionPlanModel {
  final String id;
  final String? name;
  final double? price;
  final int? durationDays;
  final String? description;
  final List<String>? features;
  final bool? isPopular;

  SubscriptionPlanModel({
    required this.id,
    this.name,
    this.price,
    this.durationDays,
    this.description,
    this.features,
    this.isPopular,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      name: json['name'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      durationDays: json['durationDays'] as int?,
      description: json['description'] as String?,
      features: (json['features'] as List<dynamic>?)?.cast<String>(),
      isPopular: json['isPopular'] as bool?,
    );
  }

  String get formattedPrice {
    if (price == null) return 'Free';
    return 'Rs. ${price!.toStringAsFixed(0)}';
  }
}

class SubscriptionStatusModel {
  final String? planName;
  final String? status;
  final String? startDate;
  final String? endDate;
  final int? daysRemaining;
  final String? queuedPlanName;

  SubscriptionStatusModel({
    this.planName,
    this.status,
    this.startDate,
    this.endDate,
    this.daysRemaining,
    this.queuedPlanName,
  });

  factory SubscriptionStatusModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionStatusModel(
      planName: json['planName'] as String?,
      status: json['status'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      daysRemaining: (json['daysRemaining'] as num?)?.toInt(),
      queuedPlanName: json['queuedPlanName'] as String?,
    );
  }

  bool get isActive => status?.toUpperCase() == 'ACTIVE';

  /// Returns a value between 0.0 and 1.0 representing the fraction of the
  /// subscription period that has been used.
  double get usageProgress {
    if (startDate == null || endDate == null) return 0.0;
    try {
      final start = DateTime.parse(startDate!);
      final end = DateTime.parse(endDate!);
      final totalDays = end.difference(start).inDays;
      if (totalDays <= 0) return 0.0;
      final daysUsed = totalDays - (daysRemaining ?? 0);
      return (daysUsed / totalDays).clamp(0.0, 1.0);
    } catch (_) {
      return 0.0;
    }
  }
}

class SubscriptionHistoryModel {
  final String id;
  final String? planName;
  final String? startDate;
  final String? endDate;
  final String? status;
  final double? amountPaid;

  SubscriptionHistoryModel({
    required this.id,
    this.planName,
    this.startDate,
    this.endDate,
    this.status,
    this.amountPaid,
  });

  factory SubscriptionHistoryModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistoryModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      planName: json['planName'] as String?,
      startDate: json['startDate'] as String?,
      endDate: json['endDate'] as String?,
      status: json['status'] as String?,
      amountPaid: (json['amountPaid'] as num?)?.toDouble(),
    );
  }
}
