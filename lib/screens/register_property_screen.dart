import 'package:flutter/material.dart';
import '../widgets/current_date_display.dart';

class RegisterPropertyScreen extends StatefulWidget {
  const RegisterPropertyScreen({super.key});

  @override
  State<RegisterPropertyScreen> createState() => _RegisterPropertyScreenState();
}

class _RegisterPropertyScreenState extends State<RegisterPropertyScreen> {
  int _selectedIndex = 2; // Selected Properties tab by default
  bool _enableVat = false;
  String _propertyClassification = 'Residential (Homes/Flats)';

  final TextEditingController _propertyNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final List<Map<String, dynamic>> _units = [];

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
                'Register Property',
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
                        // Back to Properties Link
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.arrow_back, size: 16, color: Color(0xFF4B5563)),
                              SizedBox(width: 8),
                              Text(
                                'Back to Properties',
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
                        
                        // Main content container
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
                              _buildPropertyInformationSection(isMobile),
                              const Divider(height: 48, color: Color(0xFFE5E7EB)),
                              _buildUnitConfigurationsSection(isMobile),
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
                    final scaffold = Scaffold.maybeOf(context);
                    if (scaffold != null && scaffold.isDrawerOpen) {
                      scaffold.closeDrawer();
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
              final scaffold = Scaffold.maybeOf(context);
              if (scaffold != null && scaffold.isDrawerOpen) {
                scaffold.closeDrawer();
              }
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
            Icons.business,
            color: Color(0xFFF43F5E),
            size: 28,
          ),
        ),
        const SizedBox(width: 16),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Register New Property',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF111827),
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Add your real estate portfolio details to the system.',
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

  Widget _buildPropertyInformationSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '1. PROPERTY INFORMATION',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Color(0xFF6B7280),
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 24),
        if (isMobile)
          Column(
            children: [
              _buildInputField('Property Name', 'e.g. Sunrise Apartments', Icons.business, _propertyNameController),
              const SizedBox(height: 20),
              _buildInputField('Location Address', 'e.g. Baneshwor, Kathmandu', Icons.location_on, _locationController),
            ],
          )
        else
          Row(
            children: [
              Expanded(child: _buildInputField('Property Name', 'e.g. Sunrise Apartments', Icons.business, _propertyNameController)),
              const SizedBox(width: 24),
              Expanded(child: _buildInputField('Location Address', 'e.g. Baneshwor, Kathmandu', Icons.location_on, _locationController)),
            ],
          ),
        const SizedBox(height: 20),
        _buildInputField('Description (Optional)', 'Provide details about the property\'s features...', Icons.description, _descriptionController, maxLines: 3),
        const SizedBox(height: 24),
        
        // Property Classification Selectable Cards
        const Text(
          'Property Classification',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 12),
        if (isMobile)
          Column(
            children: [
              _buildClassificationCard('Residential (Homes/Flats)', Icons.home, 'Residential', 'Homes, flats, apartments', true),
              const SizedBox(height: 12),
              _buildClassificationCard('Commercial (Shops/Offices)', Icons.storefront, 'Commercial', 'Shops, office spaces', true),
              const SizedBox(height: 12),
              _buildClassificationCard('Mixed Use', Icons.business_center, 'Mixed Use', 'Combined use spaces', true),
            ],
          )
        else
          Row(
            children: [
              _buildClassificationCard('Residential (Homes/Flats)', Icons.home, 'Residential', 'Homes, flats, apartments', false),
              const SizedBox(width: 16),
              _buildClassificationCard('Commercial (Shops/Offices)', Icons.storefront, 'Commercial', 'Shops, office spaces', false),
              const SizedBox(width: 16),
              _buildClassificationCard('Mixed Use', Icons.business_center, 'Mixed Use', 'Combined use spaces', false),
            ],
          ),
        const SizedBox(height: 24),

        // VAT Switch Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _enableVat ? const Color(0xFFFFF0F2) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _enableVat ? const Color(0xFFD81B60).withOpacity(0.3) : const Color(0xFFE5E7EB),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _enableVat ? const Color(0xFFD81B60).withOpacity(0.1) : const Color(0xFFE5E7EB).withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.receipt_long,
                  color: _enableVat ? const Color(0xFFD81B60) : const Color(0xFF6B7280),
                  size: 22,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Enable External VAT Billing',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Creates a value added tax billing system. Keep disabled for tax-inclusive pricing.',
                      style: const TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _enableVat,
                activeColor: const Color(0xFFD81B60),
                onChanged: (value) {
                  setState(() {
                    _enableVat = value;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildClassificationCard(String classification, IconData icon, String title, String subtitle, bool isMobile) {
    final isSelected = _propertyClassification == classification;
    final cardContent = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFFFF0F2) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFFD81B60) : const Color(0xFFE5E7EB),
          width: isSelected ? 2.0 : 1.0,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFD81B60).withOpacity(0.1) : const Color(0xFFF3F4F6),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isSelected ? const Color(0xFFD81B60) : const Color(0xFF6B7280),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: isSelected ? const Color(0xFFD81B60) : const Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isSelected ? const Color(0xFFD81B60).withOpacity(0.8) : const Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    return isMobile
        ? GestureDetector(
            onTap: () => setState(() => _propertyClassification = classification),
            child: cardContent,
          )
        : Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _propertyClassification = classification),
              child: cardContent,
            ),
          );
  }

  Widget _buildInputField(String label, String hint, IconData prefixIcon, TextEditingController controller, {int maxLines = 1}) {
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
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(prefixIcon, color: const Color(0xFF9CA3AF), size: 20),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD81B60), width: 2.0),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUnitConfigurationsSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '2. UNIT CONFIGURATIONS',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFF6B7280),
                letterSpacing: 1.0,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => _showAddUnitBottomSheet(),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Unit', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF0F2),
                foregroundColor: const Color(0xFFD81B60),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_units.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
              border: Border.all(
                color: const Color(0xFFE5E7EB),
                style: BorderStyle.solid,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFF0F2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.home_work_outlined,
                    color: Color(0xFFD81B60),
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'No units configured yet',
                  style: TextStyle(
                    color: Color(0xFF111827),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Add units/spaces to publish individual lease rates.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _units.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final unit = _units[index];
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3F4F6),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.meeting_room, color: Color(0xFF4B5563), size: 20),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unit['name'] ?? 'Unit',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF111827)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Rent: Rs. ${unit['rent']}  |  Type: ${unit['type']}',
                            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
                      onPressed: () {
                        setState(() {
                          _units.removeAt(index);
                        });
                      },
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  void _showAddUnitBottomSheet() {
    final nameController = TextEditingController();
    final rentController = TextEditingController();
    String selectedType = 'Apartment';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Configure New Unit',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: 'Unit Name / Number',
                      hintText: 'e.g. Flat 101, Suite B',
                      prefixIcon: const Icon(Icons.meeting_room, size: 20),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFD81B60), width: 2.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: rentController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Expected Monthly Rent (Rs.)',
                      hintText: 'e.g. 15000',
                      prefixIcon: const Icon(Icons.payments_outlined, size: 20),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFD81B60), width: 2.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Unit Space Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF374151))),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                    ),
                    items: ['Apartment', 'Room', 'Office', 'Shop', 'Floor']
                        .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() {
                          selectedType = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      if (nameController.text.isNotEmpty && rentController.text.isNotEmpty) {
                        setState(() {
                          _units.add({
                            'name': nameController.text,
                            'rent': rentController.text,
                            'type': selectedType,
                          });
                        });
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD81B60),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Add to Configurations', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          },
        );
      },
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
                  content: Text('Property Saved Successfully'),
                  backgroundColor: Color(0xFF10B981),
                ),
              );
              Navigator.pop(context);
            },
            icon: const Icon(Icons.save_outlined, size: 18),
            label: const Text('Save Property & Units'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD81B60),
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
                content: Text('Property Saved Successfully'),
                backgroundColor: Color(0xFF10B981),
              ),
            );
            Navigator.pop(context);
          },
          icon: const Icon(Icons.save_outlined, size: 18),
          label: const Text('Save Property & Units'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD81B60),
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
