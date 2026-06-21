/// Dashboard statistics matching GET /api/v1/landlord/dashboard-stats.
class DashboardStats {
  final int totalProperties;
  final int totalUnits;
  final int activeTenants;
  final double collectedIncome;
  final double pendingDues;
  final int incomingPartnerships;
  final int pendingContracts;
  final int occupiedUnits;
  final List<GraphDataPoint> graphData;

  DashboardStats({
    this.totalProperties = 0,
    this.totalUnits = 0,
    this.activeTenants = 0,
    this.collectedIncome = 0,
    this.pendingDues = 0,
    this.incomingPartnerships = 0,
    this.pendingContracts = 0,
    this.occupiedUnits = 0,
    this.graphData = const [],
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] as Map<String, dynamic>? ?? json;
    final graphList = json['graphData'] as List<dynamic>? ?? [];

    return DashboardStats(
      totalProperties: (stats['totalProperties'] as num?)?.toInt() ?? 0,
      totalUnits: (stats['totalUnits'] as num?)?.toInt() ?? 0,
      activeTenants: (stats['activeTenants'] as num?)?.toInt() ?? 0,
      collectedIncome: (stats['collectedIncome'] as num?)?.toDouble() ?? 0,
      pendingDues: (stats['pendingDues'] as num?)?.toDouble() ?? 0,
      incomingPartnerships: (stats['incomingPartnerships'] as num?)?.toInt() ?? 0,
      pendingContracts: (stats['pendingContracts'] as num?)?.toInt() ?? 0,
      occupiedUnits: (stats['occupiedUnits'] as num?)?.toInt() ?? 0,
      graphData: graphList
          .map((e) => GraphDataPoint.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  String get formattedCollectedIncome => _formatCurrency(collectedIncome);
  String get formattedPendingDues => _formatCurrency(pendingDues);

  static String _formatCurrency(double amount) {
    if (amount >= 1000000) {
      return 'Rs. ${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      final formatted = amount.toStringAsFixed(0);
      final result = StringBuffer();
      int count = 0;
      for (int i = formatted.length - 1; i >= 0; i--) {
        result.write(formatted[i]);
        count++;
        if (count == 3 && i > 0) {
          result.write(',');
          count = 0;
        } else if (count > 3 && (count - 3) % 2 == 0 && i > 0) {
          result.write(',');
        }
      }
      return 'Rs. ${result.toString().split('').reversed.join()}';
    }
    return 'Rs. ${amount.toStringAsFixed(0)}';
  }
}

class GraphDataPoint {
  final String name;
  final double income;
  final double dues;

  GraphDataPoint({
    required this.name,
    this.income = 0,
    this.dues = 0,
  });

  factory GraphDataPoint.fromJson(Map<String, dynamic> json) {
    return GraphDataPoint(
      name: json['name'] as String? ?? '',
      income: (json['income'] as num?)?.toDouble() ?? 0,
      dues: (json['dues'] as num?)?.toDouble() ?? 0,
    );
  }
}
