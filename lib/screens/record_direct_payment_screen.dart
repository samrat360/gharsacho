import 'package:flutter/material.dart';
import '../services/tenant_service.dart';
import '../services/payment_service.dart';
import '../models/tenant_model.dart';
import '../models/payment_model.dart';
import '../core/api_exception.dart';
import '../widgets/current_date_display.dart';

class RecordDirectPaymentScreen extends StatefulWidget {
  const RecordDirectPaymentScreen({super.key});

  @override
  State<RecordDirectPaymentScreen> createState() => _RecordDirectPaymentScreenState();
}

class _RecordDirectPaymentScreenState extends State<RecordDirectPaymentScreen> {
  int _selectedIndex = 8; // Accounting Log tab index
  
  List<TenantModel> _tenants = [];
  TenantModel? _selectedTenant;
  
  final _amountController = TextEditingController();
  final _remarksController = TextEditingController();
  
  String _allocationMode = 'AUTO'; // 'AUTO' or 'MANUAL'
  DateTime _paymentDate = DateTime.now();
  String _paymentMethod = 'Cash';
  String? _simulatedReceiptFile;
  
  List<PaymentModel> _unpaidInvoices = [];
  final List<String> _selectedInvoiceIds = [];
  
  bool _loadingTenants = true;
  bool _loadingInvoices = false;
  bool _submitting = false;
  String? _error;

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
  void initState() {
    super.initState();
    _loadTenants();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadTenants() async {
    setState(() {
      _loadingTenants = true;
      _error = null;
    });
    try {
      final response = await TenantService.getTenants(limit: 100);
      setState(() {
        _tenants = response.items;
        _loadingTenants = false;
      });
    } catch (e) {
      setState(() {
        _error = e is ApiException ? e.message : 'Failed to load tenants.';
        _loadingTenants = false;
      });
    }
  }

  Future<void> _loadUnpaidInvoices(String tenantId) async {
    setState(() {
      _loadingInvoices = true;
      _unpaidInvoices = [];
      _selectedInvoiceIds.clear();
    });
    try {
      final invoices = await PaymentService.getUnpaidInvoices(tenantId);
      setState(() {
        _unpaidInvoices = invoices;
        _loadingInvoices = false;
      });
    } catch (_) {
      setState(() {
        _loadingInvoices = false;
      });
    }
  }

  Future<void> _submitPayment() async {
    if (_selectedTenant == null) {
      _showSnackBar('Please select a tenant.', Colors.red);
      return;
    }
    
    final amtText = _amountController.text.trim();
    if (amtText.isEmpty) {
      _showSnackBar('Please enter a received amount.', Colors.red);
      return;
    }
    
    final amt = double.tryParse(amtText);
    if (amt == null || amt <= 0) {
      _showSnackBar('Please enter a valid positive amount.', Colors.red);
      return;
    }

    if (_allocationMode == 'MANUAL' && _selectedInvoiceIds.isEmpty) {
      _showSnackBar('Please select at least one invoice for manual allocation.', Colors.red);
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      final formattedDate = "${_paymentDate.year}-${_paymentDate.month.toString().padLeft(2, '0')}-${_paymentDate.day.toString().padLeft(2, '0')}";
      await PaymentService.recordDirectPayment(
        tenantId: _selectedTenant!.id,
        receivedAmount: amt,
        paymentMethod: _paymentMethod,
        paymentDate: formattedDate,
        remarks: _remarksController.text.isNotEmpty ? _remarksController.text.trim() : null,
        allocationMode: _allocationMode,
        selectedInvoiceIds: _allocationMode == 'MANUAL' ? _selectedInvoiceIds : null,
        receiptFilePath: _simulatedReceiptFile,
      );

      _showSnackBar('Payment recorded successfully.', const Color(0xFF10B981));
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      _showSnackBar(e is ApiException ? e.message : 'Failed to record payment.', Colors.red);
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  void _showSnackBar(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: color,
      ),
    );
  }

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
                'Record Payment',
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
                    child: Center(
                      child: Container(
                        constraints: BoxConstraints(maxWidth: isDesktop ? 680 : double.infinity),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: _loadingTenants
                            ? const Center(child: CircularProgressIndicator())
                            : _error != null
                                ? Center(
                                    child: Column(
                                      children: [
                                        Text(_error!, style: const TextStyle(color: Colors.red)),
                                        const SizedBox(height: 16),
                                        ElevatedButton(onPressed: _loadTenants, child: const Text('Retry')),
                                      ],
                                    ),
                                  )
                                : _buildFormContent(isMobile),
                      ),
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

  Widget _buildFormContent(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Title Row
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: Color(0xFFE11D48),
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Record Direct Payment',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF111827),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Manually enter and allocate offline payments from tenants.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Color(0xFF9CA3AF)),
            ),
          ],
        ),
        const Divider(height: 40, color: Color(0xFFE5E7EB)),

        // Select Tenant *
        const Text(
          'Select Tenant *',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<TenantModel>(
              value: _selectedTenant,
              hint: const Text('-- Choose a Tenant --', style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 14)),
              isExpanded: true,
              style: const TextStyle(color: Color(0xFF111827), fontSize: 14, fontWeight: FontWeight.w500),
              icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF6B7280)),
              onChanged: (TenantModel? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedTenant = newValue;
                  });
                  _loadUnpaidInvoices(newValue.id);
                }
              },
              items: _tenants.map<DropdownMenuItem<TenantModel>>((TenantModel tenant) {
                return DropdownMenuItem<TenantModel>(
                  value: tenant,
                  child: Text('${tenant.fullName} (${tenant.propertyName ?? 'No Property'} - ${tenant.unitNumber ?? ''})'),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Received Amount (Rs.) *
        const Text(
          'Received Amount (Rs.) *',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827), fontWeight: FontWeight.w500),
          decoration: const InputDecoration(
            hintText: 'e.g. 15000',
          ),
        ),
        const SizedBox(height: 20),

        // Allocation Mode *
        const Text(
          'Allocation Mode *',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFAFAFA),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            children: [
              RadioListTile<String>(
                value: 'AUTO',
                groupValue: _allocationMode,
                activeColor: const Color(0xFFD81B60),
                title: const Text(
                  'Auto-allocate to oldest dues first (Default)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                ),
                onChanged: (val) {
                  setState(() {
                    _allocationMode = val!;
                  });
                },
              ),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),
              RadioListTile<String>(
                value: 'MANUAL',
                groupValue: _allocationMode,
                activeColor: const Color(0xFFD81B60),
                title: const Text(
                  'Manually allocate to selected dues',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF111827)),
                ),
                onChanged: (val) {
                  if (_selectedTenant == null) {
                    _showSnackBar('Please select a tenant first to view invoices.', Colors.amber);
                    return;
                  }
                  setState(() {
                    _allocationMode = val!;
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Dynamic Unpaid Invoices list if MANUAL mode is active
        if (_allocationMode == 'MANUAL' && _selectedTenant != null) ...[
          const Text(
            'Select Outstanding Invoices to Pay *',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
          ),
          const SizedBox(height: 8),
          _loadingInvoices
              ? const Center(child: Padding(padding: EdgeInsets.all(12.0), child: CircularProgressIndicator()))
              : _unpaidInvoices.isEmpty
                  ? Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: const Text(
                        'No unpaid invoices found for this tenant.',
                        style: TextStyle(color: Color(0xFFB45309), fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                    )
                  : Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _unpaidInvoices.length,
                        separatorBuilder: (c, i) => const Divider(height: 1, color: Color(0xFFE5E7EB)),
                        itemBuilder: (context, idx) {
                          final inv = _unpaidInvoices[idx];
                          final isChecked = _selectedInvoiceIds.contains(inv.id);
                          return CheckboxListTile(
                            value: isChecked,
                            activeColor: const Color(0xFFD81B60),
                            title: Text(
                              'Ref: ${inv.refId ?? inv.id.substring(0, 8).toUpperCase()}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF111827)),
                            ),
                            subtitle: Text('Due: ${inv.formattedDueDate} • Period: ${inv.period ?? "N/A"}'),
                            secondary: Text(
                              inv.formattedRemainingAmount,
                              style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            onChanged: (bool? val) {
                              setState(() {
                                if (val == true) {
                                  _selectedInvoiceIds.add(inv.id);
                                } else {
                                  _selectedInvoiceIds.remove(inv.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                    ),
          const SizedBox(height: 20),
        ],

        // Payment Date * & Payment Method *
        if (isMobile) ...[
          _buildDatePickerField('Payment Date *'),
          const SizedBox(height: 20),
          _buildPaymentMethodDropdown(),
        ] else
          Row(
            children: [
              Expanded(child: _buildDatePickerField('Payment Date *')),
              const SizedBox(width: 24),
              Expanded(child: _buildPaymentMethodDropdown()),
            ],
          ),
        const SizedBox(height: 20),

        // Remarks
        const Text(
          'Remarks',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _remarksController,
          maxLines: 3,
          style: const TextStyle(fontSize: 14, color: Color(0xFF111827), fontWeight: FontWeight.w500),
          decoration: const InputDecoration(
            hintText: 'Optional notes...',
            contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
        const SizedBox(height: 20),

        // Receipt / Payment Proof (Optional)
        const Text(
          'Receipt / Payment Proof (Optional)',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ElevatedButton(
              onPressed: () {
                // Simulate file selection
                setState(() {
                  _simulatedReceiptFile = 'simulated_receipt_image.png';
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFF0F2),
                foregroundColor: const Color(0xFFE11D48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              child: const Text('Choose File', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _simulatedReceiptFile ?? 'No file chosen',
                style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13, overflow: TextOverflow.ellipsis),
              ),
            ),
            if (_simulatedReceiptFile != null)
              IconButton(
                onPressed: () {
                  setState(() {
                    _simulatedReceiptFile = null;
                  });
                },
                icon: const Icon(Icons.clear, color: Color(0xFFEF4444), size: 18),
              ),
          ],
        ),
        const Divider(height: 48, color: Color(0xFFE5E7EB)),

        // Actions
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              child: const Text('Cancel'),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: _submitting ? null : _submitPayment,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                backgroundColor: const Color(0xFFE11D48),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              child: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Record Payment'),
            ),
          ],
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
          decoration: InputDecoration(
            hintText: '${_paymentDate.day.toString().padLeft(2, '0')}/${_paymentDate.month.toString().padLeft(2, '0')}/${_paymentDate.year}',
            suffixIcon: const Icon(
              Icons.calendar_today_outlined,
              color: Color(0xFF9CA3AF),
              size: 18,
            ),
          ),
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _paymentDate,
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (picked != null) {
              setState(() {
                _paymentDate = picked;
              });
            }
          },
        ),
      ],
    );
  }

  Widget _buildPaymentMethodDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Payment Method *',
          style: TextStyle(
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
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFE5E7EB), width: 1.5),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _paymentMethod,
              isExpanded: true,
              style: const TextStyle(
                color: Color(0xFF111827),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF6B7280)),
              onChanged: (String? val) {
                if (val != null) {
                  setState(() {
                    _paymentMethod = val;
                  });
                }
              },
              items: <String>['Cash', 'Bank Transfer', 'eSewa', 'Khalti', 'ConnectIPS']
                  .map<DropdownMenuItem<String>>((String val) {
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
                    Navigator.pop(context);
                  },
                ),
              );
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
}
