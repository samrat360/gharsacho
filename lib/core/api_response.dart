/// Generic API response wrappers matching the backend's standard format.

class ApiResponse<T> {
  final String status;
  final String? message;
  final T? data;

  ApiResponse({
    required this.status,
    this.message,
    this.data,
  });

  bool get isSuccess => status == 'success';

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic json)? fromJsonT,
  ) {
    return ApiResponse<T>(
      status: json['status'] as String? ?? 'error',
      message: json['message'] as String?,
      data: json['data'] != null && fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
    );
  }
}

/// Paginated response matching the standardized pagination schema from
/// the mobile readiness review.
class PaginatedResponse<T> {
  final int page;
  final int limit;
  final int total;
  final int totalPages;
  final List<T> items;

  PaginatedResponse({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.items,
  });

  bool get hasMore => page < totalPages;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) fromJsonT,
  ) {
    final data = json['data'] as Map<String, dynamic>? ?? json;

    final dynamic rawItems = data['items'] ?? 
                             data['properties'] ?? 
                             data['tenants'] ?? 
                             data['payments'] ?? 
                             data['contracts'] ?? 
                             data['notifications'] ?? 
                             data['partnerships'] ?? 
                             data['requests'] ??
                             (data is List ? data : null);

    final List<dynamic> list = rawItems is List ? rawItems : [];

    return PaginatedResponse<T>(
      page: data['page'] as int? ?? 1,
      limit: data['limit'] as int? ?? 20,
      total: data['total'] as int? ?? 0,
      totalPages: data['totalPages'] as int? ?? 1,
      items: list.map((e) => fromJsonT(e as Map<String, dynamic>)).toList(),
    );
  }
}
