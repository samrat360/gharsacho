class MenuItemModel {
  final String id;
  final String name;
  final double price;
  final String description;
  final String imageUrl;
  final String category;
  final bool isAvailable;
  final String? tag; // e.g. 'Available', 'Best Seller', 'Out of Stock'

  MenuItemModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.isAvailable,
    this.tag,
  });
}

class MenuMockData {
  static List<MenuItemModel> getMenuItems() {
    return [
      MenuItemModel(
        id: 'm1',
        name: 'Summer Fresh Salad',
        price: 12.50,
        description:
            'Hand-picked organic greens with lemon-tahini dressing and roasted almonds.',
        imageUrl:
            'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?w=400&fit=crop',
        category: 'Appetizers',
        isAvailable: true,
        tag: 'Available',
      ),
      MenuItemModel(
        id: 'm2',
        name: 'Signature Wagyu Burger',
        price: 18.00,
        description:
            'Wagyu beef patty, aged cheddar, truffle aioli on a toasted brioche bun.',
        imageUrl:
            'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=400&fit=crop',
        category: 'Mains',
        isAvailable: true,
        tag: 'Best Seller',
      ),
      MenuItemModel(
        id: 'm3',
        name: 'Molten Lava Cake',
        price: 9.50,
        description:
            'Dark chocolate fondant with a warm core and vanilla bean gelato.',
        imageUrl:
            'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?w=400&fit=crop',
        category: 'Desserts',
        isAvailable: false,
        tag: 'Out of Stock',
      ),
      MenuItemModel(
        id: 'm4',
        name: 'Citrus Mint Cooler',
        price: 6.50,
        description:
            'Freshly squeezed lime, crushed mint, soda, and agave nectar syrup.',
        imageUrl:
            'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?w=400&fit=crop',
        category: 'Drinks',
        isAvailable: true,
      ),
      MenuItemModel(
        id: 'm5',
        name: 'Chicken Sekuwa',
        price: 14.00,
        description:
            'Traditional Nepalese spiced grilled chicken served with mustard oil drizzle.',
        imageUrl:
            'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?w=400&fit=crop',
        category: 'Appetizers',
        isAvailable: true,
        tag: 'Popular',
      ),
      MenuItemModel(
        id: 'm6',
        name: 'Garlic Naan',
        price: 3.50,
        description:
            'Freshly baked tandoori flatbread brushed with garlic and butter.',
        imageUrl:
            'https://images.unsplash.com/photo-1601050690597-df056fb4ce78?w=400&fit=crop',
        category: 'Mains',
        isAvailable: true,
      ),
    ];
  }
}
