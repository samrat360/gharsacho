enum OrderStage {
  pending,
  confirmed,
  preparing,
  ready,
  served,
}

class OrderModel {
  final String orderId;
  final String tableId;
  final double amount;
  OrderStage stage;
  final String timeAgo;
  final List<String> items;

  OrderModel({
    required this.orderId,
    required this.tableId,
    required this.amount,
    required this.stage,
    required this.timeAgo,
    required this.items,
  });
}

class OrderMockData {
  static List<OrderModel> getOrders() {
    return [
      OrderModel(
        orderId: '#BB21',
        tableId: '12',
        amount: 42.00,
        stage: OrderStage.preparing,
        timeAgo: '14 min ago',
        items: [
          '2x Momo Platter',
          '4x Coke',
        ],
      ),
      OrderModel(
        orderId: '#8835',
        tableId: '03',
        amount: 18.50,
        stage: OrderStage.ready,
        timeAgo: '22 min ago',
        items: [
          '1x Signature Burger',
        ],
      ),
      OrderModel(
        orderId: '#8824',
        tableId: '08',
        amount: 24.00,
        stage: OrderStage.pending,
        timeAgo: '2 min ago',
        items: [
          '1x Thali Set',
        ],
      ),
    ];
  }
}
