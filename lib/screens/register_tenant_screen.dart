import 'package:flutter/material.dart';

class RegisterTenantScreen extends StatefulWidget {
  const RegisterTenantScreen({super.key});

  @override
  State<RegisterTenantScreen> createState() => _RegisterTenantScreenState();
}

class _RegisterTenantScreenState extends State<RegisterTenantScreen> {
  int _selectedIndex = 4; // Selected Tenants tab by default
  String _selectedUnit = '-- Select an available unit --';
  String _rentDueDateType = 'English / Gregorian (AD)';
  String _rentDueDay = '1';
  String _rentCycle = 'Monthly';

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
    final isMobile = screenWidth <= 600;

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
                'Register Tenant',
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Back Link
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(Icons.arrow_back, size: 16, color: Color(0xFF4B5563)),
                              SizedBox(width: 8),
                              Text(
                                'Back to Tenants',
                                style: TextStyle(
                                  color: Color(0xFF4B5563),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Form Container
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildHeaderTitleSection(),
                              const Divider(height: 48, color: Color(0xFFE5E7EB)),
                              _buildTenantInformationSection(isMobile),
                              const Divider(height: 48, color: Color(0xFFE5E7EB)),
                              _buildLeaseAssignmentSection(isMobile),
                              const SizedBox(height: 40),
                              _buildActionButtons(isMobile, context),
                            ],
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

  Widget _buildHeaderTitleSection() {
    return Row(
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF0F2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.person_add_alt_1_outlined,
            color: Color(0xFFF43F5E),
            size: 28,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Register New Tenant',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF111827),
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Create a tenant profile and initiate a lease agreement.',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTenantInformationSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: const [
            Icon(Icons.person_outline, color: Color(0xFF10B981), size: 20),
            SizedBox(width: 8),
            Text(
              'Tenant Information',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (isMobile)
          Column(
            children: [
              _buildInputField('Full Name', 'Enter full name'),
              const SizedBox(height: 20),
              _buildInputField('Email Address (Used For Login)', 'email@example.com'),
              const SizedBox(height: 20),
              _buildInputField('Phone Number', 'Enter phone number'),
              const SizedBox(height: 20),
              _buildInputField('Permanent Address', 'Enter permanent address'),
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildInputField('Full Name', 'Enter full name')),
                  const SizedBox(width: 24),
                  Expanded(child: _buildInputField('Email Address (Used For Login)', 'email@example.com')),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _buildInputField('Phone Number', 'Enter phone number')),
                  const SizedBox(width: 24),
                  Expanded(child: _buildInputField('Permanent Address', 'Enter permanent address')),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildLeaseAssignmentSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: const [
            Icon(Icons.vpn_key_outlined, color: Color(0xFFF59E0B), size: 20),
            SizedBox(width: 8),
            Text(
              'Lease & Unit Assignment',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        
        // Assign to Property Unit Dropdown
        const Text(
          'Assign to Property Unit',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedUnit,
              isExpanded: true,
              style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w500),
              icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6B7280)),
              onChanged: (String? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedUnit = newValue;
                  });
                }
              },
              items: <String>[
                '-- Select an available unit --',
                'Sunrise Apartments - Flat 101',
                'Sunrise Apartments - Flat 102',
              ].map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'You have no available units. Please add a property and units first.',
          style: TextStyle(color: Color(0xFFEF4444), fontSize: 11, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 20),

        if (isMobile)
          Column(
            children: [
              _buildDropdownField('Rent Due Date Type', ['English / Gregorian (AD)', 'Nepali / Bikram Sambat (BS)'], _rentDueDateType, (v) => setState(() => _rentDueDateType = v!)),
              const SizedBox(height: 20),
              _buildDropdownField('Rent Due Day', List.generate(31, (i) => '${i + 1}'), _rentDueDay, (v) => setState(() => _rentDueDay = v!)),
              const SizedBox(height: 20),
              _buildDatePickerField('Lease Start Date (AD)'),
              const SizedBox(height: 20),
              _buildDatePickerField('Lease End Date (AD)'),
              const SizedBox(height: 20),
              _buildInputField('Gross Monthly Rent (Rs.)', 'e.g. 25000'),
              const SizedBox(height: 20),
              _buildInputField('Deposit Amount (Rs.)', 'e.g. 50000'),
              const SizedBox(height: 20),
              _buildDropdownField('Rent Cycle', ['Monthly', 'Quarterly', 'Yearly'], _rentCycle, (v) => setState(() => _rentCycle = v!)),
              const SizedBox(height: 20),
              _buildInputField('Yearly Increment (%)', '0'),
            ],
          )
        else
          Column(
            children: [
              Row(
                children: [
                  Expanded(child: _buildDropdownField('Rent Due Date Type', ['English / Gregorian (AD)', 'Nepali / Bikram Sambat (BS)'], _rentDueDateType, (v) => setState(() => _rentDueDateType = v!))),
                  const SizedBox(width: 24),
                  Expanded(child: _buildDropdownField('Rent Due Day', List.generate(31, (i) => '${i + 1}'), _rentDueDay, (v) => setState(() => _rentDueDay = v!))),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _buildDatePickerField('Lease Start Date (AD)')),
                  const SizedBox(width: 24),
                  Expanded(child: _buildDatePickerField('Lease End Date (AD)')),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _buildInputField('Gross Monthly Rent (Rs.)', 'e.g. 25000')),
                  const SizedBox(width: 24),
                  Expanded(child: _buildInputField('Deposit Amount (Rs.)', 'e.g. 50000')),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _buildDropdownField('Rent Cycle', ['Monthly', 'Quarterly', 'Yearly'], _rentCycle, (v) => setState(() => _rentCycle = v!))),
                  const SizedBox(width: 24),
                  Expanded(child: _buildInputField('Yearly Increment (%)', '0')),
                ],
              ),
            ],
          ),
        const SizedBox(height: 24),

        // File upload 1: Lease Contract
        const Text(
          'Lease Contract / Agreement',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        _buildUploadBox('Click to upload PDF, JPG, JPEG, or PNG', 'Required before the tenant registration is completed.'),
        
        const SizedBox(height: 20),
        
        // File upload 2: Identification Document
        const Text(
          'Identification Document',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        _buildUploadBox('Upload PDF, JPG, JPEG, or PNG', 'Required for tenant identity verification.'),
      ],
    );
  }

  Widget _buildInputField(String label, String hint) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF374151),
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField(String label, List<String> items, String value, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF374151),
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF6B7280)),
              onChanged: onChanged,
              items: items.map<DropdownMenuItem<String>>((String val) {
                return DropdownMenuItem<String>(
                  value: val,
                  child: Text(val),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePickerField(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF374151),
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          readOnly: true,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w500,
          ),
          decoration: const InputDecoration(
            hintText: 'dd/mm/yyyy',
            suffixIcon: Icon(
              Icons.calendar_today_outlined,
              color: Color(0xFF9CA3AF),
              size: 18,
            ),
          ),
          onTap: () {
            showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
          },
        ),
      ],
    );
  }

  Widget _buildUploadBox(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
      ),
      child: Column(
        children: [
          const Icon(Icons.cloud_upload_outlined, color: Color(0xFF10B981), size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF4B5563)),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isMobile, BuildContext context) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tenant Registered & Lease Activated'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
              Navigator.pop(context);
            },
            icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
            label: const Text('Register Tenant & Lease'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF43F5E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF374151),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF374151),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          ),
          child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 16),
        ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tenant Registered & Lease Activated'),
                backgroundColor: Color(0xFF10B981),
              ),
            );
            Navigator.pop(context);
          },
          icon: const Icon(Icons.assignment_turned_in_outlined, size: 18),
          label: const Text('Register Tenant & Lease'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF43F5E), // Red
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
        ),
      ],
    );
  }
}
