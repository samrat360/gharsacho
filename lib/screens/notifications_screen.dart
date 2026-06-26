import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../services/notification_service.dart';
import '../services/auth_service.dart';
import '../models/notification_model.dart';
import '../core/api_exception.dart';
import '../widgets/current_date_display.dart';

class NotificationsScreen extends StatefulWidget {
  final bool embedMode;
  const NotificationsScreen({super.key, this.embedMode = false});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _selectedIndex = 9;
  String _selectedFilter = 'All';
  List<NotificationModel> _notifications = [];
  bool _isLoading = true;
  String? _error;
  final int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final response = await NotificationService.getNotifications(
        page: _currentPage,
        limit: 50,
      );
      if (!mounted) return;
      setState(() {
        _notifications = response.items;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() { _error = e.message; _isLoading = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = 'Failed to load notifications.'; _isLoading = false; });
    }
  }

  Future<void> _handleMarkAllRead() async {
    try {
      await NotificationService.markAllRead();
      _loadNotifications();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: const Color(0xFFEF4444)),
      );
    }
  }

  Future<void> _handleClearAll() async {
    try {
      await NotificationService.clearAll();
      _loadNotifications();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: const Color(0xFFEF4444)),
      );
    }
  }

  Future<void> _handleSignOut() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Icons.dashboard_outlined, 'title': 'Dashboard'},
    {'icon': Icons.credit_card_outlined, 'title': 'My Subscription'},
    {'icon': Icons.business_outlined, 'title': 'Properties'},
    {'icon': Icons.home_work_outlined, 'title': 'Rental'},
    {'icon': Icons.people_outline, 'title': 'Tenants'},
    {'icon': Icons.handshake_outlined, 'title': 'Partnership Requests'},
    {'icon': Icons.description_outlined, 'title': 'Lease Contracts'},
    {'icon': Icons.support_agent_outlined, 'title': 'Agents'},
    {'icon': Icons.account_balance_wallet_outlined, 'title': 'Accounting Log'},
    {'icon': Icons.notifications_none_outlined, 'title': 'Notifications'},
    {'icon': Icons.settings_outlined, 'title': 'Settings'},
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1024;
    final isTablet = screenWidth > 600 && screenWidth <= 1024;
    final isMobile = screenWidth <= 600;

    if (widget.embedMode) {
      return _buildMainContent(isDesktop, isTablet, isMobile, context);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      drawer: !isDesktop
          ? Drawer(
              child: _buildSidebarContent(),
            )
          : null,
      appBar: !isDesktop
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 1,
              title: const Text(
                'Notifications',
                style: TextStyle(
                  color: Color(0xFF111827),
                  fontWeight: FontWeight.bold,
                ),
              ),
              iconTheme: const IconThemeData(color: Color(0xFF111827)),
            )
          : null,
      body: Row(
        children: [
          if (isDesktop)
            Container(
              width: 260,
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(right: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: _buildSidebarContent(),
            ),
          Expanded(
            child: Column(
              children: [
                if (isDesktop) _buildHeader(context),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24.0),
                    child: _buildMainContent(isDesktop, isTablet, isMobile, context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.domain,
                  color: Color(0xFFE11D48),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'GharSacho',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF111827),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _menuItems.length,
            itemBuilder: (context, index) {
              final item = _menuItems[index];
              final isSelected = index == _selectedIndex;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  selected: isSelected,
                  selectedTileColor: const Color(0xFFFFF1F2),
                  leading: Icon(
                    item['icon'],
                    color: isSelected ? const Color(0xFFE11D48) : const Color(0xFF6B7280),
                  ),
                  title: Text(
                    item['title'],
                    style: TextStyle(
                      color: isSelected ? const Color(0xFFE11D48) : const Color(0xFF4B5563),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                    if (index == 0) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    }
                  },
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: ListTile(
            leading: const Icon(Icons.logout, color: Color(0xFFE11D48)),
            title: const Text(
              'Sign Out',
              style: TextStyle(
                color: Color(0xFFE11D48),
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
            onTap: () {
              _handleSignOut();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          const Icon(Icons.calendar_today_outlined, color: Color(0xFF6B7280), size: 20),
          const SizedBox(width: 8),
          const CurrentDateDisplay(),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(Icons.language, size: 16, color: Color(0xFF6B7280)),
                SizedBox(width: 6),
                Text('नेपाली', style: TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE5E7EB)),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notifications_none_outlined, size: 20, color: Color(0xFF4B5563)),
          ),
          const SizedBox(width: 16),
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFE2E8F0),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('GA', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                ),
              ),
              const SizedBox(width: 12),
              const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Gaurav', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111827), fontSize: 13)),
                  Text('LANDLORD', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildMainContent(bool isDesktop, bool isTablet, bool isMobile, BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title block and action buttons
        if (isMobile)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notifications Feed',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF111827),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Track rent payments, contract milestones, agent activity, and commission events in real time.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _buildActionButtons(),
                ),
              ),
            ],
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifications Feed',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Track rent payments, contract milestones, agent activity, and commission events in real time.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Row(
                children: _buildActionButtons(),
              ),
            ],
          ),
        const SizedBox(height: 24),

        // Filter / Search bar section
        if (isMobile)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSearchBar(),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: _buildFilterChips(),
                ),
              ),
            ],
          )
        else
          Row(
            children: [
              Row(
                children: _buildFilterChips(),
              ),
              const Spacer(),
              SizedBox(width: 300, child: _buildSearchBar()),
            ],
          ),
        const SizedBox(height: 24),

        // Loading / Error / Content
        if (_isLoading)
          const Center(child: Padding(
            padding: EdgeInsets.all(48),
            child: CircularProgressIndicator(color: Color(0xFFF43F5E)),
          ))
        else if (_error != null)
          Center(child: Padding(
            padding: const EdgeInsets.all(48),
            child: Column(
              children: [
                const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 48),
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: Color(0xFF6B7280))),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _loadNotifications,
                  child: const Text('Retry'),
                ),
              ],
            ),
          ))
        else if (_notifications.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.all(48),
            child: Text('No notifications.', style: TextStyle(color: Color(0xFF6B7280))),
          ))
        else
          ..._notifications.map((n) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildNotificationCard(n, isMobile),
          )),

        if (!_isLoading && _notifications.isNotEmpty)
          Center(
            child: Text(
              'Showing ${_notifications.length} notification${_notifications.length != 1 ? 's' : ''}',
              style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildActionButtons() {
    return [
      Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE5E7EB)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.sync, color: Color(0xFF6B7280), size: 20),
      ),
      const SizedBox(width: 8),
      ElevatedButton.icon(
        onPressed: _handleMarkAllRead,
        icon: const Icon(Icons.mark_email_read_outlined, size: 16),
        label: const Text('Mark All Read'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE2E8F0),
          foregroundColor: const Color(0xFF475569),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
      const SizedBox(width: 8),
      ElevatedButton.icon(
        onPressed: _handleClearAll,
        icon: const Icon(Icons.delete_outline, size: 16),
        label: const Text('Clear All'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF4444),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
    ];
  }

  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search notifications...',
        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 14),
        prefixIcon: const Icon(Icons.search, color: Color(0xFF9CA3AF), size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF43F5E), width: 1.5),
        ),
      ),
    );
  }

  List<Widget> _buildFilterChips() {
    final filters = ['All', 'Unread', 'Transactions', 'Alerts', 'System'];
    return filters.map((filter) {
      final isSelected = _selectedFilter == filter;
      return GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
          });
        },
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEF4444) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? null : Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Text(
            filter,
            style: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF6B7280),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildNotificationCard(NotificationModel notification, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: notification.isRead ? Colors.white : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.shield_outlined, color: Color(0xFF64748B), size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isMobile)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title ?? 'Notification',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              notification.typeLabel,
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.access_time, color: Color(0xFF9CA3AF), size: 12),
                          const SizedBox(width: 4),
                          Text(
                            notification.formattedDate,
                            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            notification.title ?? 'Notification',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              notification.typeLabel,
                              style: const TextStyle(color: Color(0xFF64748B), fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.access_time, color: Color(0xFF9CA3AF), size: 14),
                          const SizedBox(width: 4),
                          Text(
                            notification.formattedDate,
                            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                Text(
                  notification.message ?? '',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF4B5563),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
