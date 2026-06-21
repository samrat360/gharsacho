enum TableStatus {
  available,
  occupied,
  billRequested,
  eating,
  justSent,
}

enum OrderStatus {
  preparing,
  ready,
  served,
}

class OrderItem {
  final String name;
  OrderStatus status;
  final String note;
  final int quantity;

  OrderItem({
    required this.name,
    required this.status,
    required this.note,
    required this.quantity,
  });
}

class TableModel {
  final String id;
  TableStatus status;
  final String timeAgo;
  final String itemsDescription;
  final double amount;
  final int guestCount;
  final String lastActivity;
  final List<OrderItem> orders;

  TableModel({
    required this.id,
    required this.status,
    required this.timeAgo,
    required this.itemsDescription,
    required this.amount,
    required this.guestCount,
    required this.lastActivity,
    required this.orders,
  });
}

class MockData {
  static List<TableModel> getTables() {
    return [
      TableModel(
        id: '08',
        status: TableStatus.occupied,
        timeAgo: '24m ago',
        itemsDescription: '4 items active',
        amount: 142.50,
        guestCount: 4,
        lastActivity: '24m ago',
        orders: [
          OrderItem(
            name: 'Chicken Sekuwa',
            status: OrderStatus.ready,
            note: 'Spicy',
            quantity: 2,
          ),
          OrderItem(
            name: 'Garlic Naan',
            status: OrderStatus.ready,
            note: 'Butter',
            quantity: 3,
          ),
          OrderItem(
            name: 'Momo Platter (12 pcs)',
            status: OrderStatus.preparing,
            note: 'No cilantro',
            quantity: 1,
          ),
          OrderItem(
            name: 'Coca Cola',
            status: OrderStatus.served,
            note: 'Cold',
            quantity: 4,
          ),
        ],
      ),
      TableModel(
        id: '01',
        status: TableStatus.available,
        timeAgo: 'Clean',
        itemsDescription: 'Open Table',
        amount: 0.0,
        guestCount: 0,
        lastActivity: '1h ago',
        orders: [],
      ),
      TableModel(
        id: '12',
        status: TableStatus.billRequested,
        timeAgo: 'Bill Requested',
        itemsDescription: 'Order Complete',
        amount: 89.00,
        guestCount: 4,
        lastActivity: '4m ago',
        orders: [
          OrderItem(
            name: 'Momo Platter (12 pcs)',
            status: OrderStatus.preparing,
            note: 'No cilantro',
            quantity: 2,
          ),
          OrderItem(
            name: 'Chicken Thali Set',
            status: OrderStatus.ready,
            note: 'Standard spice',
            quantity: 1,
          ),
          OrderItem(
            name: 'Iced Tea',
            status: OrderStatus.served,
            note: 'Extra ice',
            quantity: 4,
          ),
        ],
      ),
      TableModel(
        id: '05',
        status: TableStatus.eating,
        timeAgo: '12m ago',
        itemsDescription: 'Eating',
        amount: 56.20,
        guestCount: 2,
        lastActivity: '12m ago',
        orders: [
          OrderItem(
            name: 'Chicken Sekuwa',
            status: OrderStatus.ready,
            note: 'Medium spice',
            quantity: 1,
          ),
          OrderItem(
            name: 'Garlic Naan',
            status: OrderStatus.served,
            note: 'No butter',
            quantity: 2,
          ),
        ],
      ),
      TableModel(
        id: '03',
        status: TableStatus.justSent,
        timeAgo: 'Just Sent',
        itemsDescription: 'Cooking (3)',
        amount: 210.45,
        guestCount: 3,
        lastActivity: '1m ago',
        orders: [
          OrderItem(
            name: 'Momo Platter (12 pcs)',
            status: OrderStatus.preparing,
            note: 'Spicy dipping sauce',
            quantity: 3,
          ),
        ],
      ),
      TableModel(
        id: '02',
        status: TableStatus.available,
        timeAgo: 'Clean',
        itemsDescription: 'Open Table',
        amount: 0.0,
        guestCount: 0,
        lastActivity: '2h ago',
        orders: [],
      ),
    ];
  }
}
