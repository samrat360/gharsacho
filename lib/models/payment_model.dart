/// Payment/Invoice model matching /api/v1/payments responses.
class PaymentModel {
  final String id;
  final String? refId;
  final String? dueDate;
  final String? period;
  final String? tenantName;
  final String? tenantId;
  final String? type;
  final double? originalAmount;
  final double? paidAmount;
  final double? remainingAmount;
  final String? status;
  final String? paymentMethod;
  final String? receiptUrl;
  final String? remarks;
  final String? createdAt;

  PaymentModel({
    required this.id,
    this.refId,
    this.dueDate,
    this.period,
    this.tenantName,
    this.tenantId,
    this.type,
    this.originalAmount,
    this.paidAmount,
    this.remainingAmount,
    this.status,
    this.paymentMethod,
    this.receiptUrl,
    this.remarks,
    this.createdAt,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      refId: json['refId'] as String?,
      dueDate: json['dueDate'] as String?,
      period: json['period'] as String?,
      tenantName: json['tenantName'] as String? ?? json['tenant']?['fullName'] as String?,
      tenantId: json['tenantId'] as String? ?? json['tenant']?['id'] as String?,
      type: json['type'] as String?,
      originalAmount: (json['originalAmount'] as num?)?.toDouble() ?? (json['amount'] as num?)?.toDouble(),
      paidAmount: (json['paidAmount'] as num?)?.toDouble(),
      remainingAmount: (json['remainingAmount'] as num?)?.toDouble(),
      status: json['status'] as String?,
      paymentMethod: json['paymentMethod'] as String?,
      receiptUrl: json['receiptUrl'] as String?,
      remarks: json['remarks'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }

  bool get isOverdue => status?.toUpperCase() == 'OVERDUE';
  bool get isVerified => status?.toUpperCase() == 'VERIFIED';
  bool get isPending => status?.toUpperCase() == 'PENDING';

  String get formattedOriginalAmount => _formatAmount(originalAmount);
  String get formattedPaidAmount => _formatAmount(paidAmount);
  String get formattedRemainingAmount => _formatAmount(remainingAmount);

  String get formattedDueDate {
    if (dueDate == null) return '';
    try {
      final date = DateTime.parse(dueDate!);
      const days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
      const months = ['January', 'February', 'March', 'April', 'May', 'June',
                      'July', 'August', 'September', 'October', 'November', 'December'];
      return 'Due ${days[date.weekday % 7]}, ${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return dueDate!;
    }
  }

  static String _formatAmount(double? amount) {
    if (amount == null) return 'Rs. 0.00';
    final parts = amount.toStringAsFixed(2).split('.');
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
    return 'Rs. $formattedInt.$decPart';
  }
}
