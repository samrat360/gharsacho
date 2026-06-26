import 'package:flutter/material.dart';
import '../services/partnership_service.dart';
import '../models/partnership_model.dart';
import '../core/api_exception.dart';
import '../services/auth_service.dart';
import '../widgets/current_date_display.dart';

class PartnershipRequestsScreen extends StatefulWidget {
  final bool embedMode;
  const PartnershipRequestsScreen({super.key, this.embedMode = false});

  @override
  State<PartnershipRequestsScreen> createState() => _PartnershipRequestsScreenState();
}

class _PartnershipRequestsScreenState extends State<PartnershipRequestsScreen> {
  int _selectedIndex = 5; // Selected Partnership Requests tab by default
  String _selectedFilter = 'ALL';

  final TextEditingController _searchController = TextEditingController();

  List<PartnershipRequestModel> _requests = [];
  bool _isLoading = true;
  String? _error;
  final int _currentPage = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await AuthService.getCachedUser();
      if (user == null) throw Exception('Not logged in');

      final response = await PartnershipService.getLandlordRequests(
        page: _currentPage,
        limit: 20,
        search: _searchController.text.isNotEmpty ? _searchController.text : null,
      );

      // Filter on client side if search is provided since backend might not support it for this endpoint yet
      List<PartnershipRequestModel> filteredData = response.items;
      if (_selectedFilter != 'ALL') {
         filteredData = filteredData.where((r) => r.statusLabel == _selectedFilter).toList();
      }

      setState(() {
        _requests = filteredData;
        _totalPages = response.totalPages;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e is ApiException ? e.message : e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _handleUpdateStatus(String id, String status) async {
    try {
      await PartnershipService.updateStatus(id, status: status);
      _loadRequests();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request $status successfully'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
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
                'Partnership Requests',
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
              Navigator.popUntil(context, (route) => route.isFirst);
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
        // Title block
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Partnership Requests',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF111827),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Review incoming rental proposals and applicant details submitted by your agents.',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
              ),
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
              Expanded(child: _buildSearchBar()),
              const SizedBox(width: 16),
              Row(
                children: _buildFilterChips(),
              ),
            ],
          ),
        const SizedBox(height: 24),

        // Main content area
        if (_isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator()))
        else if (_error != null)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                children: [
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _loadRequests, child: const Text('Retry')),
                ],
              ),
            ),
          )
        else if (_requests.isEmpty)
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF), // very light blue
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.info_outline,
                      color: Color(0xFF3B82F6),
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No partnership requests found.',
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _requests.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final request = _requests[index];
              return _buildRequestCard(request);
            },
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search by tenant name, property, unit...',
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
    final filters = ['ALL', 'PENDING', 'APPROVED', 'REJECTED', 'CONTRACT CREATED'];
    return filters.map((filter) {
      final isSelected = _selectedFilter == filter;
      return GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
          });
        },
        child: Container(
          margin: const EdgeInsets.only(left: 8),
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

  Widget _buildRequestCard(PartnershipRequestModel request) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_outline, color: Color(0xFF9CA3AF), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    request.tenantName ?? 'Unknown Tenant',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF111827)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: request.isPending ? const Color(0xFFFEF3C7) : 
                         request.isApproved ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  request.statusLabel,
                  style: TextStyle(
                    color: request.isPending ? const Color(0xFFD97706) : 
                           request.isApproved ? const Color(0xFF059669) : const Color(0xFFDC2626),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PROPERTY', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(request.propertyName ?? 'N/A', style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('UNIT', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(request.unitNumber ?? 'N/A', style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('AGENT', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(request.agentName ?? 'N/A', style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 16),
          
          // Contact Info
          Row(
            children: [
              const Icon(Icons.phone, size: 14, color: Color(0xFF9CA3AF)),
              const SizedBox(width: 6),
              Text(request.tenantPhone ?? 'N/A', style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563))),
              const SizedBox(width: 16),
              const Icon(Icons.email, size: 14, color: Color(0xFF9CA3AF)),
              const SizedBox(width: 6),
              Expanded(child: Text(request.tenantEmail ?? 'N/A', style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, size: 14, color: Color(0xFF9CA3AF)),
              const SizedBox(width: 6),
              Expanded(child: Text(request.tenantAddress ?? 'N/A', style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)))),
            ]
          ),
          
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          const SizedBox(height: 16),

          // Proposal Details
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('PROPOSED RENT', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(request.monthlyRent != null ? 'Rs. ${request.monthlyRent}' : 'N/A', style: const TextStyle(color: Color(0xFF059669), fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('MOVE-IN DATE', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(request.proposedMoveIn != null ? request.proposedMoveIn!.split('T')[0] : 'N/A', style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ],
          ),

          if (request.notes != null && request.notes!.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '"${request.notes}"',
                style: const TextStyle(color: Color(0xFF4B5563), fontStyle: FontStyle.italic, fontSize: 13),
              ),
            ),
          ],
          if (request.isPending) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => _handleUpdateStatus(request.id, 'REJECTED'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    side: const BorderSide(color: Color(0xFFEF4444)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('REJECT'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () => _handleUpdateStatus(request.id, 'APPROVED'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('APPROVE'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
