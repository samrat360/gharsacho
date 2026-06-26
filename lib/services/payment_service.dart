import '../core/api_client.dart';
import '../core/api_config.dart';
import '../core/api_response.dart';
import '../models/payment_model.dart';

/// Service for Billing & Payments Module (§6).
class PaymentService {
  static final ApiClient _client = ApiClient();

  /// GET /api/v1/payments (paginated)
  static Future<PaginatedResponse<PaymentModel>> getPayments({
    int page = 1,
    int limit = 20,
    String? search,
    String? tenantId,
    String? propertyId,
    String? status,
  }) async {
    final extra = <String, String>{};
    if (tenantId != null) extra['tenantId'] = tenantId;
    if (propertyId != null) extra['propertyId'] = propertyId;
    if (status != null) extra['status'] = status;

    final params = ApiClient.paginationParams(
      page: page,
      limit: limit,
      search: search,
      extra: extra,
    );
    final response = await _client.get(ApiConfig.payments, queryParams: params);
    return PaginatedResponse.fromJson(response, PaymentModel.fromJson);
  }

  /// POST /api/v1/payments (create tenant bill)
  static Future<Map<String, dynamic>> createBill(Map<String, dynamic> billData) async {
    return await _client.post(ApiConfig.payments, body: billData);
  }

  /// POST /api/v1/payments/direct (with receipt upload)
  static Future<Map<String, dynamic>> recordDirectPayment({
    required String tenantId,
    required double receivedAmount,
    required String paymentMethod,
    required String paymentDate,
    String? remarks,
    String allocationMode = 'AUTO',
    List<String>? selectedInvoiceIds,
    String? receiptFilePath,
  }) async {
    final fields = <String, String>{
      'tenantId': tenantId,
      'receivedAmount': receivedAmount.toString(),
      'paymentMethod': paymentMethod,
      'paymentDate': paymentDate,
      'allocationMode': allocationMode,
    };
    if (remarks != null) fields['remarks'] = remarks;
    if (selectedInvoiceIds != null) {
      fields['selectedInvoiceIds'] = selectedInvoiceIds.join(',');
    }

    if (receiptFilePath != null) {
      return await _client.uploadMultipart(
        ApiConfig.directPayment,
        fields: fields,
        files: {'receipt': receiptFilePath},
      );
    } else {
      return await _client.post(ApiConfig.directPayment, body: {
        ...fields,
        'receivedAmount': receivedAmount,
        'selectedInvoiceIds': selectedInvoiceIds,
      });
    }
  }

  /// GET /api/v1/payments/unpaid/:tenantId
  static Future<List<PaymentModel>> getUnpaidInvoices(String tenantId) async {
    final response = await _client.get(ApiConfig.unpaidInvoices(tenantId));
    final data = response['data'] as List<dynamic>? ?? [];
    return data.map((e) => PaymentModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// GET /api/v1/payments/:id
  static Future<PaymentModel> getPaymentReceipt(String id) async {
    final response = await _client.get(ApiConfig.paymentById(id));
    final data = response['data'] as Map<String, dynamic>;
    return PaymentModel.fromJson(data);
  }

  /// PATCH /api/v1/payments/:id
  static Future<String> updatePaymentStatus(String id, String status) async {
    final response = await _client.patch(
      ApiConfig.paymentById(id),
      body: {'status': status},
    );
    return response['message'] as String? ?? 'Payment status updated.';
  }

  /// GET /api/v1/payments/arrears/:tenantId
  static Future<Map<String, dynamic>> getTenantArrears(String tenantId) async {
    return await _client.get(ApiConfig.tenantArrears(tenantId));
  }

  /// POST /api/v1/payments/schedule/generate
  static Future<Map<String, dynamic>> generatePaymentSchedule(Map<String, dynamic> data) async {
    return await _client.post(ApiConfig.paymentScheduleGenerate, body: data);
  }

  /// GET /api/v1/payments/schedule/:tenantId
  static Future<Map<String, dynamic>> getTenantDueSchedule(String tenantId) async {
    return await _client.get(ApiConfig.tenantDueSchedule(tenantId));
  }

  /// POST /api/v1/payments/multi-month
  static Future<Map<String, dynamic>> createMultiMonthBill(Map<String, dynamic> data) async {
    return await _client.post(ApiConfig.multiMonthBill, body: data);
  }

  /// POST /api/v1/payments/bulk-upload (multipart file upload)
  static Future<Map<String, dynamic>> bulkUploadPayments(String filePath) async {
    return await _client.uploadMultipart(
      ApiConfig.bulkUploadPayments,
      files: {'file': filePath},
    );
  }
}
