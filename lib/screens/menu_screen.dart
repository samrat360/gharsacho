import 'package:flutter/material.dart';
import '../models/table_model.dart';
import '../models/menu_item_model.dart';

class MenuScreen extends StatefulWidget {
  final TableModel table;

  const MenuScreen({super.key, required this.table});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<MenuItemModel> _menuItems = MenuMockData.getMenuItems();

  String _searchQuery = '';
  String _selectedCategory = 'All';

  // State: Cart map of { menuItemId : quantity }
  final Map<String, int> _cart = {};
  String _specialNotes = '';

  // Bottom drawer expand state
  bool _isCartExpanded = false;

  void _addToCart(MenuItemModel item) {
    setState(() {
      _cart[item.id] = (_cart[item.id] ?? 0) + 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${item.name} to order list'),
        duration: const Duration(milliseconds: 600),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _incrementCartItem(String itemId) {
    setState(() {
      _cart[itemId] = (_cart[itemId] ?? 0) + 1;
    });
  }

  void _decrementCartItem(String itemId) {
    setState(() {
      final currentQty = _cart[itemId] ?? 0;
      if (currentQty > 1) {
        _cart[itemId] = currentQty - 1;
      } else {
        _cart.remove(itemId);
      }
    });
  }

  void _clearCart() {
    setState(() {
      _cart.clear();
      _specialNotes = '';
    });
  }

  double _getCartTotal() {
    double total = 0.0;
    _cart.forEach((itemId, qty) {
      final item = _menuItems.firstWhere((m) => m.id == itemId);
      total += item.price * qty;
    });
    return total;
  }

  int _getCartCount() {
    return _cart.values.fold(0, (sum, val) => sum + val);
  }

  void _showNotesDialog() {
    final notesController = TextEditingController(text: _specialNotes);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Special Notes'),
        content: TextField(
          controller: notesController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'e.g. No cilantro, extra spicy...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _specialNotes = notesController.text.trim();
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF5A0E1A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _sendToKitchen() {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your order cart is empty!'),
          backgroundColor: Color(0xFF8B2635),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Convert cart items to OrderItems
    final newOrderItems = <OrderItem>[];
    _cart.forEach((itemId, qty) {
      final menuItem = _menuItems.firstWhere((m) => m.id == itemId);
      newOrderItems.add(
        OrderItem(
          name: menuItem.name,
          status: OrderStatus.preparing,
          note: _specialNotes.isNotEmpty ? _specialNotes : 'Standard preparation',
          quantity: qty,
        ),
      );
    });

    // Update parent table model
    final updatedTable = widget.table;
    updatedTable.orders.addAll(newOrderItems);
    updatedTable.status = TableStatus.justSent;

    // Recalculate bill amount
    double addedAmount = 0.0;
    _cart.forEach((itemId, qty) {
      final item = _menuItems.firstWhere((m) => m.id == itemId);
      addedAmount += item.price * qty;
    });

    // Mock direct reflection on table total bill
    // Table model uses a mutable TableModel amount
    final reflectionAmount = updatedTable.amount + addedAmount;
    final finalTable = TableModel(
      id: updatedTable.id,
      status: TableStatus.justSent,
      timeAgo: 'Just Sent',
      itemsDescription: 'Cooking (${updatedTable.orders.length})',
      amount: reflectionAmount,
      guestCount: updatedTable.guestCount == 0 ? 2 : updatedTable.guestCount,
      lastActivity: '1m ago',
      orders: updatedTable.orders,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sent ${newOrderItems.length} items to the kitchen!'),
        backgroundColor: const Color(0xFF5A0E1A),
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.pop(context, finalTable);
  }

  List<MenuItemModel> _getFilteredItems() {
    return _menuItems.where((item) {
      final matchesSearch =
          item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              item.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = _getFilteredItems();
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 900 ? 3 : (screenWidth > 600 ? 2 : 1);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF9F9),
      body: SafeArea(
        child: Stack(
          children: [
            // Scrollable Menu List
            Positioned.fill(
              child: Column(
                children: [
                  // App Bar
                  _buildAppBar(),

                  // Search Bar
                  _buildSearchBar(),

                  // Categories Filter List
                  _buildCategoryChips(),

                  // Grid view of food cards
                  Expanded(
                    child: screenWidth <= 600
                        ? ListView.separated(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(
                              left: 16,
                              right: 16,
                              top: 8,
                              bottom: 96,
                            ),
                            itemCount: filteredItems.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 16),
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              return SizedBox(height: 380, child: _buildMenuCard(item));
                            },
                          )
                        : GridView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.only(
                              left: 16,
                              right: 16,
                              top: 8,
                              bottom: 96, // extra spacing so cart drawer doesn't block
                            ),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: screenWidth > 600 ? 0.95 : 0.88,
                            ),
                            itemCount: filteredItems.length,
                            itemBuilder: (context, index) {
                              final item = filteredItems[index];
                              return _buildMenuCard(item);
                            },
                          ),
                  ),
                ],
              ),
            ),

            // Draggable slide-up bottom order drawer
            _buildBottomCartDrawer(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFF2D6D9),
            width: 1.0,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF5A0E1A)),
          ),
          const Icon(
            Icons.restaurant,
            color: Color(0xFF5A0E1A),
            size: 20,
          ),
          const SizedBox(width: 8),
          const Text(
            'HamroFood',
            style: TextStyle(
              color: Color(0xFF5A0E1A),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          // Table Context Indicator Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F0FD),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD6E4FA), width: 1.0),
            ),
            child: Text(
              'Table ${widget.table.id}',
              style: const TextStyle(
                color: Color(0xFF1E6FD9),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5B3B7), width: 1.0),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Color(0xFF8B2635), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Search menu items...',
                hintStyle: TextStyle(color: Color(0xFFC08A8E), fontSize: 14),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              style: const TextStyle(
                color: Color(0xFF5A0E1A),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    final categories = ['All', 'Appetizers', 'Mains', 'Drinks', 'Desserts'];

    return Container(
      height: 40,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (c, i) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = _selectedCategory == cat;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = cat;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF5A0E1A) : const Color(0xFFFFF0F1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  cat,
                  style: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF5A0E1A),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuCard(MenuItemModel item) {
    Color tagColor = Colors.transparent;
    Color textColor = Colors.transparent;
    String tagLabel = '';

    if (item.tag != null) {
      if (item.tag == 'Available') {
        tagColor = const Color(0xFFE2F9EE);
        textColor = const Color(0xFF1B8755);
        tagLabel = 'Available';
      } else if (item.tag == 'Best Seller') {
        tagColor = const Color(0xFFFFF0F1);
        textColor = const Color(0xFF8B2635);
        tagLabel = 'Best Seller';
      } else if (item.tag == 'Out of Stock') {
        tagColor = const Color(0xFFECE6E7);
        textColor = const Color(0xFF6E5D60);
        tagLabel = 'Out of Stock';
      } else {
        tagColor = const Color(0xFFFFF0F1);
        textColor = const Color(0xFF8B2635);
        tagLabel = item.tag!;
      }
    }

    final isAvailable = item.isAvailable;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF2D6D9), width: 1.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A0E17).withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image + Tag Overlay
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: isAvailable
                        ? Image.network(
                            item.imageUrl,
                            fit: BoxFit.cover,
                          )
                        : ColorFiltered(
                            colorFilter: const ColorFilter.matrix([
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0.2126, 0.7152, 0.0722, 0, 0,
                              0,      0,      0,      1, 0,
                            ]),
                            child: Image.network(
                              item.imageUrl,
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                  if (item.tag != null)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: tagColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tagLabel,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Text Details
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E1012),
                          ),
                        ),
                      ),
                      Text(
                        '\$${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Color(0xFF8B2635),
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF8C7A7C),
                      fontSize: 11,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Button
                  isAvailable
                      ? SizedBox(
                          height: 38,
                          child: ElevatedButton(
                            onPressed: () => _addToCart(item),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE2F0FD),
                              foregroundColor: const Color(0xFF1E6FD9),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.add, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'Add to Order',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SizedBox(
                          height: 38,
                          child: ElevatedButton(
                            onPressed: null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFFFF0F1),
                              disabledBackgroundColor: const Color(0xFFFFF0F1),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.block_flipped,
                                  size: 14,
                                  color: const Color(0xFF5A0E1A).withOpacity(0.3),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Unavailable',
                                  style: TextStyle(
                                    color:
                                        const Color(0xFF5A0E1A).withOpacity(0.3),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomCartDrawer() {
    final cartCount = _getCartCount();
    final cartTotal = _getCartTotal();
    final cartItems = _cart.entries.toList();

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.fastOutSlowIn,
        height: _isCartExpanded ? 380 : 80,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF4A0E17).withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, -6),
            ),
          ],
          border: Border.all(
            color: const Color(0xFFF2D6D9),
            width: 1.0,
          ),
        ),
        child: Column(
          children: [
            // Drawer Drag Handle & Toggle trigger area
            GestureDetector(
              onTap: () {
                if (cartCount > 0) {
                  setState(() {
                    _isCartExpanded = !_isCartExpanded;
                  });
                }
              },
              behavior: HitTestBehavior.opaque,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5B3B7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        // Cart count icon
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: Color(0xFF5A0E1A),
                            shape: BoxShape.circle,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Icon(
                                Icons.shopping_basket_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                              if (cartCount > 0)
                                Positioned(
                                  top: 4,
                                  right: 4,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF8B2635),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      '$cartCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 8,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Current Order',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E1012),
                          ),
                        ),
                        const Spacer(),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Total Amount',
                              style: TextStyle(
                                fontSize: 10,
                                color: Color(0xFF8C7A7C),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '\$${cartTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF1E1012),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),

            // Expanded Cart Content
            if (_isCartExpanded)
              Expanded(
                child: Column(
                  children: [
                    const Divider(color: Color(0xFFF2D6D9), height: 1),
                    Expanded(
                      child: cartCount == 0
                          ? _buildEmptyCart()
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.all(16),
                              itemCount: cartItems.length,
                              separatorBuilder: (c, i) =>
                                  const Divider(color: Color(0xFFFFF0F1), height: 16),
                              itemBuilder: (context, index) {
                                final entry = cartItems[index];
                                final item = _menuItems
                                    .firstWhere((m) => m.id == entry.key);
                                return _buildCartItemRow(item, entry.value);
                              },
                            ),
                    ),
                    const Divider(color: Color(0xFFF2D6D9), height: 1),
                    // Action Buttons Footer
                    _buildCartFooterActions(),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyCart() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.shopping_basket_outlined,
          color: Color(0xFFE5B3B7),
          size: 40,
        ),
        SizedBox(height: 8),
        Text(
          'Your cart is empty',
          style: TextStyle(
            color: Color(0xFF8C7A7C),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildCartItemRow(MenuItemModel item, int qty) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1012),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '\$${item.price.toStringAsFixed(2)} each',
                style: const TextStyle(
                  color: Color(0xFF8C7A7C),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        // Qty controls
        Row(
          children: [
            GestureDetector(
              onTap: () => _decrementCartItem(item.id),
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF0F1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.remove, size: 14, color: Color(0xFF5A0E1A)),
              ),
            ),
            Container(
              constraints: const BoxConstraints(minWidth: 32),
              alignment: Alignment.center,
              child: Text(
                '$qty',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1012),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _incrementCartItem(item.id),
              child: Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF0F1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, size: 14, color: Color(0xFF5A0E1A)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCartFooterActions() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: _clearCart,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF8B2635),
                      side: const BorderSide(color: Color(0xFFE5B3B7), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Clear All',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 44,
                  child: OutlinedButton(
                    onPressed: _showNotesDialog,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF5A0E1A),
                      side: const BorderSide(color: Color(0xFFE5B3B7), width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      _specialNotes.isEmpty ? 'Special Notes' : 'Notes Saved ✓',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _sendToKitchen,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5A0E1A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Send to Kitchen',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
