import 'package:flutter/material.dart';

class AccountingLogScreen extends StatefulWidget {
  final bool embedMode;
  const AccountingLogScreen({super.key, this.embedMode = false});

  @override
  State<AccountingLogScreen> createState() => _AccountingLogScreenState();
}

import '../services/payment_service.dart';
import '../models/payment_model.dart';
import '../core/api_exception.dart';
import '../services/auth_service.dart';

class _AccountingLogScreenState extends State<AccountingLogScreen> {
  int _selectedIndex = 8; // Selected Accounting Log tab by default
  String _selectedStatus = 'All Statuses';
  String _selectedDateType = 'AD Dates Only';
  bool _isCollapsed = false;

  final TextEditingController _searchController = TextEditingController();

  List<PaymentModel> _payments = [];
  bool _isLoading = true;
  String? _error;
  int _currentPage = 1;
  int _totalPages = 1;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await AuthService.getCachedUser();
      if (user == null) throw Exception('Not logged in');

      final response = await PaymentService.getPayments(
        page: _currentPage,
        limit: 20,
        search: _searchController.text.isNotEmpty ? _searchController.text : null,
        status: _selectedStatus == 'All Statuses' ? null : _selectedStatus.toUpperCase(),
      );

      // In-memory filter fallback
      List<PaymentModel> filteredData = response.items;
      if (_selectedStatus != 'All Statuses') {
         filteredData = filteredData.where((p) => p.statusLabel == _selectedStatus.toUpperCase()).toList();
      }

      setState(() {
        _payments = filteredData;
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
                'Financial Ledger',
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
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tuesday, June 16, 2026',
                style: TextStyle(
                  color: Color(0xFF111827),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                'Ashadh 2, 2083 BS',
                style: TextStyle(
                  color: Color(0xFF6B7280),
                  fontSize: 12,
                ),
              ),
            ],
          ),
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
        // Header Row
        if (isMobile)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Financial Ledger',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Track rent bills, payments, and generated invoices.',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.account_balance_wallet_outlined, size: 16),
                label: const Text('Record Direct Payment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444), // Red
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
              ),
            ],
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Financial Ledger',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Track rent bills, payments, and generated invoices.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.account_balance_wallet_outlined, size: 16),
                label: const Text('Record Direct Payment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444), // Red
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
              ),
            ],
          ),
        const SizedBox(height: 24),

        // Filter / Search bar section
        _buildFiltersRow(isMobile),
        const SizedBox(height: 24),

        // Group Header (2026 AD)
        _buildGroupHeader(),
        const SizedBox(height: 12),

        // Ledger Table/Cards
        if (!_isCollapsed)
          _buildLedgerContent(isMobile),
      ],
    );
  }

  Widget _buildFiltersRow(bool isMobile) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSearchBar(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildDropdown(_selectedStatus, (v) => setState(() => _selectedStatus = v!))),
              const SizedBox(width: 12),
              Expanded(child: _buildDropdown(_selectedDateType, (v) => setState(() => _selectedDateType = v!))),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: _buildSearchBar()),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.filter_list, color: Color(0xFF6B7280), size: 20),
        ),
        const SizedBox(width: 12),
        _buildDropdown(_selectedStatus, (v) => setState(() => _selectedStatus = v!)),
        const SizedBox(width: 12),
        _buildDropdown(_selectedDateType, (v) => setState(() => _selectedDateType = v!)),
      ],
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search by Tenant Name or Ref ID...',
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

  Widget _buildDropdown(String value, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          style: const TextStyle(color: Color(0xFF4B5563), fontSize: 13, fontWeight: FontWeight.bold),
          icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6B7280)),
          onChanged: onChanged,
          items: [value].map<DropdownMenuItem<String>>((String val) {
            return DropdownMenuItem<String>(
              value: val,
              child: Text(val),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildGroupHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              '2026 AD',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
            ),
            SizedBox(height: 2),
            Text(
              '15 payments • Rs. 835,200',
              style: TextStyle(color: Color(0xFF6B7280), fontSize: 12),
            ),
          ],
        ),
        TextButton(
          onPressed: () {
            setState(() {
              _isCollapsed = !_isCollapsed;
            });
          },
          child: Text(
            _isCollapsed ? 'EXPAND' : 'COLLAPSE',
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildLedgerContent(bool isMobile) {
    if (_isLoading) {
      return const Center(child: Padding(padding: EdgeInsets.all(40.0), child: CircularProgressIndicator()));
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            children: [
              Text(_error!, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: _loadPayments, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    if (_payments.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: const Center(
          child: Text('No payments found.', style: TextStyle(color: Color(0xFF6B7280))),
        ),
      );
    }

    if (isMobile) {
      return ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _payments.length,
        separatorBuilder: (c, i) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final payment = _payments[index];
          return _buildLedgerMobileCard(payment);
        },
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Table(
          columnWidths: const {
            0: FlexColumnWidth(2.2),
            1: FlexColumnWidth(1.8),
            2: FlexColumnWidth(1.0),
            3: FlexColumnWidth(1.3),
            4: FlexColumnWidth(1.0),
            5: FlexColumnWidth(1.3),
            6: FlexColumnWidth(1.2),
            7: FlexColumnWidth(2.0),
          },
          children: [
            // Table Header
            TableRow(
              decoration: const BoxDecoration(color: Color(0xFFFAFAFA)),
              children: [
                _buildTableHeaderCell('REF ID / DATE (AD)'),
                _buildTableHeaderCell('TENANT'),
                _buildTableHeaderCell('TYPE'),
                _buildTableHeaderCell('ORIGINAL AMT'),
                _buildTableHeaderCell('PAID AMT'),
                _buildTableHeaderCell('REMAINING AMT'),
                _buildTableHeaderCell('STATUS'),
                _buildTableHeaderCell('ACTIONS'),
              ],
            ),
            // Table Rows
            ..._payments.map((payment) {
              return TableRow(
                children: [
                  // Ref ID & Date
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(payment.refId ?? payment.id.substring(0, 8).toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF111827))),
                        const SizedBox(height: 4),
                        Text(payment.formattedDueDate, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
                        Text(payment.period ?? '', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11)),
                      ],
                    ),
                  ),
                  // Tenant
                  _buildTableCell(payment.tenantName ?? 'N/A', isBold: true),
                  // Type
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          payment.type ?? 'RENT',
                          style: const TextStyle(color: Color(0xFF2E7D32), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                  // Original Amt
                  _buildTableCell(payment.formattedOriginalAmount),
                  // Paid Amt
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        payment.formattedPaidAmount,
                        style: const TextStyle(color: Color(0xFF2E7D32), fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  // Remaining Amt
                  _buildTableCell(payment.formattedRemainingAmount),
                  // Status
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: payment.isOverdue ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          payment.status?.toUpperCase() ?? 'PENDING',
                          style: TextStyle(
                            color: payment.isOverdue ? const Color(0xFFEF4444) : const Color(0xFF16A34A),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Actions
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      children: [
                        if (payment.isOverdue) ...[
                          OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFEF4444),
                              side: const BorderSide(color: Color(0xFFEF4444)),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: const Text('VERIFY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFEF4444)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.receipt_long, color: Color(0xFFEF4444), size: 16),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildLedgerMobileCard(PaymentModel payment) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(payment.refId ?? payment.id.substring(0, 8).toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF111827))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: payment.isOverdue ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  payment.status?.toUpperCase() ?? 'PENDING',
                  style: TextStyle(
                    color: payment.isOverdue ? const Color(0xFFEF4444) : const Color(0xFF16A34A),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildMobileRow('TENANT', payment.tenantName ?? 'N/A'),
          _buildMobileRow('TYPE', payment.type ?? 'RENT', isBadge: true),
          _buildMobileRow('ORIGINAL AMT', payment.formattedOriginalAmount),
          _buildMobileRow('PAID AMT', payment.formattedPaidAmount, isGreenText: true),
          _buildMobileRow('REMAINING AMT', payment.formattedRemainingAmount),
          const Divider(height: 24, color: Color(0xFFE5E7EB)),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (payment.isOverdue) ...[
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFEF4444),
                    side: const BorderSide(color: Color(0xFFEF4444)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('VERIFY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
              ],
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFEF4444)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.receipt_long, color: Color(0xFFEF4444), size: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMobileRow(String label, String value, {bool isBadge = false, bool isGreenText = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280), fontWeight: FontWeight.bold)),
          if (isBadge)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                value,
                style: const TextStyle(color: Color(0xFF2E7D32), fontSize: 9, fontWeight: FontWeight.bold),
              ),
            )
          else
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isGreenText ? const Color(0xFF2E7D32) : const Color(0xFF111827),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTableHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF6B7280),
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildTableCell(String text, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: TextStyle(
            color: const Color(0xFF111827),
            fontSize: 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
