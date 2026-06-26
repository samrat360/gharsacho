import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:developer' as developer;
import '../services/tenant_service.dart';
import '../services/payment_service.dart';
import '../models/tenant_model.dart';
import '../models/payment_model.dart';
import '../core/api_exception.dart';
import '../core/api_config.dart';
import 'record_direct_payment_screen.dart';

class TenantDetailsScreen extends StatefulWidget {
  final String tenantId;

  const TenantDetailsScreen({super.key, required this.tenantId});

  @override
  State<TenantDetailsScreen> createState() => _TenantDetailsScreenState();
}

class _TenantDetailsScreenState extends State<TenantDetailsScreen> {
  bool _isLoading = true;
  String? _error;
  TenantModel? _tenant;
  List<PaymentModel> _payments = [];
  int _selectedTab = 0; // 0: Monthly Invoices, 1: Payment Records, 2: Direct Payments

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final tenant = await TenantService.getTenantDetails(widget.tenantId);
      final paymentsRes = await PaymentService.getPayments(tenantId: widget.tenantId, limit: 100);

      // ── DEBUG: Log parsed tenant fields ──
      developer.log(
        'PARSED TENANT: id=${tenant.id}, name=${tenant.fullName}, '
        'email=${tenant.email}, phone=${tenant.phoneNumber}, '
        'property=${tenant.propertyName}, unit=${tenant.unitNumber}, '
        'floor=${tenant.floor}, area=${tenant.areaSqFt}, '
        'unitType=${tenant.unitType}, status=${tenant.status}, '
        'leaseStart=${tenant.leaseStart}, leaseEnd=${tenant.leaseEnd}, '
        'rent=${tenant.grossMonthlyRent}, currentRent=${tenant.currentRent}, '
        'deposit=${tenant.deposit}, increment=${tenant.yearlyIncrementPercent}, '
        'totalPaid=${tenant.totalPaid}, totalPending=${tenant.totalPending}, '
        'agent=${tenant.agentName}, '
        'identFile=${tenant.identificationFileName}, '
        'agreeFile=${tenant.agreementFileName}',
        name: 'TenantDetailsScreen',
      );
      // ── END DEBUG ──

      if (!mounted) return;
      setState(() {
        _tenant = tenant;
        _payments = paymentsRes.items;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to load tenant details.';
        _isLoading = false;
      });
    }
  }

  String _buildPublicUrl(String token) {
    return '${ApiConfig.baseUrl}/public/tenant/$token';
  }

  void _showShareDialog() {
    if (_tenant == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ShareTenantSheet(
        tenantId: widget.tenantId,
        tenantName: _tenant!.fullName,
        existingToken: _tenant!.sharingToken,
        buildPublicUrl: _buildPublicUrl,
        onTokenUpdated: (newToken) {
          setState(() {
            // Update the local tenant model with the new token
            _tenant = TenantModel(
              id: _tenant!.id,
              fullName: _tenant!.fullName,
              email: _tenant!.email,
              phoneNumber: _tenant!.phoneNumber,
              permanentAddress: _tenant!.permanentAddress,
              propertyName: _tenant!.propertyName,
              unitNumber: _tenant!.unitNumber,
              propertyLocation: _tenant!.propertyLocation,
              leaseStart: _tenant!.leaseStart,
              leaseEnd: _tenant!.leaseEnd,
              agentName: _tenant!.agentName,
              rentCycle: _tenant!.rentCycle,
              grossMonthlyRent: _tenant!.grossMonthlyRent,
              deposit: _tenant!.deposit,
              yearlyIncrementPercent: _tenant!.yearlyIncrementPercent,
              currentRent: _tenant!.currentRent,
              totalPaid: _tenant!.totalPaid,
              totalPending: _tenant!.totalPending,
              status: _tenant!.status,
              sharingToken: newToken,
              floor: _tenant!.floor,
              areaSqFt: _tenant!.areaSqFt,
              unitType: _tenant!.unitType,
              identificationFileUrl: _tenant!.identificationFileUrl,
              identificationFileName: _tenant!.identificationFileName,
              identificationUploadedAt: _tenant!.identificationUploadedAt,
              agreementFileUrl: _tenant!.agreementFileUrl,
              agreementFileName: _tenant!.agreementFileName,
              agreementUploadedAt: _tenant!.agreementUploadedAt,
            );
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          'Tenant Details',
          style: TextStyle(color: Color(0xFF111827), fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF111827)),
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFFF43F5E)));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 48),
            const SizedBox(height: 16),
            Text(_error!, style: const TextStyle(color: Color(0xFF6B7280))),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (_tenant == null) {
      return const Center(child: Text('Tenant not found.'));
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 900;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _buildProfileCard(),
                      const SizedBox(height: 24),
                      _buildPaymentSummaryCard(),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 7,
                  child: Column(
                    children: [
                      _buildActiveLeaseCard(context),
                      const SizedBox(height: 24),
                      _buildChartCard(),
                    ],
                  ),
                ),
              ],
            )
          else
            Column(
              children: [
                _buildProfileCard(),
                const SizedBox(height: 24),
                _buildPaymentSummaryCard(),
                const SizedBox(height: 24),
                _buildActiveLeaseCard(context),
                const SizedBox(height: 24),
                _buildChartCard(),
              ],
            ),
          const SizedBox(height: 24),
          _buildMonthlyInvoicesSection(),
          const SizedBox(height: 24),
          _buildDangerZone(),
        ],
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFF43F5E),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                _tenant!.initials,
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _tenant!.fullName,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF111827)),
          ),
          const SizedBox(height: 4),
          Text(
            'Lease Started ${_formatDateStr(_tenant!.leaseStart)}',
            style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: (_tenant!.status?.toUpperCase() == 'ACTIVE' || _tenant!.status == null)
                  ? const Color(0xFFFFF1F2)
                  : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _tenant!.status?.toUpperCase() ?? 'ACTIVE',
              style: TextStyle(
                color: (_tenant!.status?.toUpperCase() == 'ACTIVE' || _tenant!.status == null)
                    ? const Color(0xFFE11D48)
                    : const Color(0xFFD97706),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildIconButton(Icons.message, const Color(0xFF10B981)),
              const SizedBox(width: 12),
              _buildIconButton(Icons.phone, const Color(0xFF8B5CF6)),
              const SizedBox(width: 12),
              _buildIconButton(Icons.share, const Color(0xFF6B7280)),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => _showShareDialog(),
              icon: const Icon(Icons.person_outline, size: 16),
              label: const Text('Share Tenant Profile'),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFE11D48),
                backgroundColor: const Color(0xFFFFF1F2),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildInfoRow(Icons.email_outlined, 'EMAIL', _tenant!.email ?? 'N/A'),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.phone_outlined, 'PHONE', _tenant!.phoneNumber ?? 'N/A'),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.location_on_outlined, 'PERMANENT ADDRESS', _tenant!.permanentAddress ?? 'N/A'),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.badge_outlined, size: 18, color: Color(0xFF9CA3AF)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('IDENTIFICATION DOCUMENT', style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(
                      _tenant!.identificationFileName ?? 'No document uploaded',
                      style: TextStyle(
                        color: _tenant!.identificationFileName != null ? const Color(0xFFE11D48) : const Color(0xFF9CA3AF),
                        fontSize: 13,
                        decoration: _tenant!.identificationFileName != null ? TextDecoration.underline : TextDecoration.none,
                      ),
                    ),
                    if (_tenant!.identificationUploadedAt != null) ...[
                      const SizedBox(height: 4),
                      Text('Uploaded: ${_formatDateStr(_tenant!.identificationUploadedAt)}', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11)),
                    ],
                    if (_tenant!.identificationFileUrl != null) ...[
                      const SizedBox(height: 4),
                      const Text('Preview • View / Download', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildIconButton(IconData icon, Color color) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF9CA3AF)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSummaryCard() {
    final computedTotalPaid = _payments.fold<double>(0, (sum, p) => sum + (p.paidAmount ?? 0));
    final computedTotalRentPayable = _payments.fold<double>(0, (sum, p) => sum + (p.originalAmount ?? 0));

    final computedTotalPending = _payments.fold<double>(0, (sum, p) {
      if (p.status?.toUpperCase() == 'VERIFIED' || p.status?.toUpperCase() == 'PAID') return sum;
      final remaining = (p.remainingAmount ?? 0) > 0 ? p.remainingAmount! : ((p.originalAmount ?? 0) - (p.paidAmount ?? 0));
      return sum + remaining;
    });

    final partialDues = _payments.where((p) =>
      p.status?.toUpperCase() != 'VERIFIED' && p.status?.toUpperCase() != 'PAID' && (p.paidAmount ?? 0) > 0
    ).fold<double>(0, (sum, p) {
      final remaining = (p.remainingAmount ?? 0) > 0 ? p.remainingAmount! : ((p.originalAmount ?? 0) - (p.paidAmount ?? 0));
      return sum + remaining;
    });

    final outstandingDues = computedTotalPending - partialDues;

    final rentDueCount = _payments.where((p) =>
      p.status?.toUpperCase() != 'VERIFIED' && p.status?.toUpperCase() != 'PAID' && (p.type?.toUpperCase().contains('RENT') ?? true)
    ).length;

    final double paymentProgress = computedTotalRentPayable > 0
        ? (computedTotalPaid / computedTotalRentPayable).clamp(0.0, 1.0)
        : 0.0;

    final totalPaidStr = 'Rs. ${_formatNumber(computedTotalPaid)}';
    final totalPendingStr = 'Rs. ${_formatNumber(computedTotalPending)}';
    final totalRentPayableStr = 'Rs. ${_formatNumber(computedTotalRentPayable > 0 ? computedTotalRentPayable : (_tenant!.grossMonthlyRent ?? 0))}';
    final outstandingDuesStr = 'Rs. ${_formatNumber(outstandingDues)}';
    final partialDuesStr = 'Rs. ${_formatNumber(partialDues)}';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('PAYMENT SUMMARY', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4B5563))),
          const SizedBox(height: 16),
          _buildSummaryRow(Icons.receipt_long, 'Total Rent Payable', totalRentPayableStr, isBold: true),
          const Divider(height: 24, color: Color(0xFFE5E7EB)),
          _buildSummaryRow(Icons.check_circle_outline, 'Total Paid', totalPaidStr, isBold: true, valueColor: const Color(0xFF10B981)),
          const Divider(height: 24, color: Color(0xFFE5E7EB)),
          _buildSummaryRow(Icons.pending_actions, 'Total Pending', totalPendingStr, isBold: true, valueColor: const Color(0xFFEF4444)),
          Padding(
            padding: const EdgeInsets.only(left: 32, top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('• Outstanding Dues', style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                Text(outstandingDuesStr, style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 32, top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('• Partial Dues', style: TextStyle(color: Color(0xFFF59E0B), fontSize: 13)),
                Text(partialDuesStr, style: const TextStyle(color: Color(0xFF111827), fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
          const Divider(height: 24, color: Color(0xFFE5E7EB)),
          _buildSummaryRow(Icons.account_balance_wallet_outlined, 'Advance Balance', 'Rs. ${_formatNumber(_tenant!.deposit ?? 0)}', isBold: true),
          const Divider(height: 24, color: Color(0xFFE5E7EB)),
          _buildSummaryRow(Icons.calendar_month_outlined, 'Rent Due Monthly Count', '$rentDueCount', isBold: true),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Payment Progress', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
              Text('${(paymentProgress * 100).toInt()}%', style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 6,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              FractionallySizedBox(
                widthFactor: paymentProgress,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String value, {bool isBold = false, Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF9CA3AF)),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 14)),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? const Color(0xFF111827),
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildActiveLeaseCard(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width <= 600;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.description, color: Color(0xFF10B981), size: 18),
                  SizedBox(width: 8),
                  Text('Active Lease Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1F2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('ACTIVE', style: TextStyle(color: Color(0xFFE11D48), fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            children: [
              _buildLeaseDetailColumn('PROPERTY', _tenant!.propertyName ?? 'N/A'),
              _buildLeaseDetailColumn('UNIT', _tenant!.unitNumber ?? 'N/A'),
              _buildLeaseDetailColumn('FLOOR', _tenant!.floor ?? 'N/A'),
              _buildLeaseDetailColumn('AREA', _tenant!.areaSqFt != null ? '${_tenant!.areaSqFt!.toStringAsFixed(0)} sqft' : 'N/A'),
              _buildLeaseDetailColumn('LEASE START', _formatDateStr(_tenant!.leaseStart)),
              _buildLeaseDetailColumn('LEASE END', _formatDateStr(_tenant!.leaseEnd)),
              _buildLeaseDetailColumn('RENT CYCLE', _tenant!.rentCycle ?? 'N/A'),
              _buildLeaseDetailColumn('TYPE', _tenant!.unitType?.toUpperCase() ?? 'N/A', valueColor: const Color(0xFF4F46E5)),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Lease Progress', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
              Text('${(_tenant!.leaseProgress * 100).toInt()}%', style: const TextStyle(color: Color(0xFF4F46E5), fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text(_formatDateStr(_tenant!.leaseStart), style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10)),
              const SizedBox(width: 8),
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: _tenant!.leaseProgress,
                      child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFF4F46E5),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(_formatDateStr(_tenant!.leaseEnd), style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 10)),
            ],
          ),
          const SizedBox(height: 24),
          isMobile
              ? Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildMoneyBlock('MONTHLY RENT', _tenant!.formattedCurrentRent, const Color(0xFFFFF1F2), const Color(0xFFE11D48))),
                        const SizedBox(width: 16),
                        Expanded(child: _buildMoneyBlock('CURRENT RENT', _tenant!.formattedCurrentRent, const Color(0xFFEFF6FF), const Color(0xFF2563EB))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildMoneyBlock('DEPOSIT', 'Rs. ${_formatNumber(_tenant!.deposit ?? 0)}', const Color(0xFFFEF3C7), const Color(0xFFD97706))),
                        const SizedBox(width: 16),
                        Expanded(child: _buildMoneyBlock('YEARLY INCREMENT', '${_tenant!.yearlyIncrementPercent ?? 0}%', const Color(0xFFF3E8FF), const Color(0xFF9333EA))),
                      ],
                    ),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _buildMoneyBlock('MONTHLY RENT', _tenant!.formattedCurrentRent, const Color(0xFFFFF1F2), const Color(0xFFE11D48))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildMoneyBlock('CURRENT RENT', _tenant!.formattedCurrentRent, const Color(0xFFEFF6FF), const Color(0xFF2563EB))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildMoneyBlock('DEPOSIT', 'Rs. ${_formatNumber(_tenant!.deposit ?? 0)}', const Color(0xFFFEF3C7), const Color(0xFFD97706))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildMoneyBlock('YEARLY INCREMENT', '${_tenant!.yearlyIncrementPercent ?? 0}%', const Color(0xFFF3E8FF), const Color(0xFF9333EA))),
                  ],
                ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: (() {
                final nextRentInvoiceList = _payments.where((p) =>
                  p.status?.toUpperCase() != 'VERIFIED' && p.status?.toUpperCase() != 'PAID'
                ).toList()..sort((a, b) => (a.dueDate ?? '').compareTo(b.dueDate ?? ''));

                final nextRentDueAmount = nextRentInvoiceList.isNotEmpty
                    ? 'Rs. ${_formatNumber((nextRentInvoiceList.first.remainingAmount ?? 0) > 0 ? nextRentInvoiceList.first.remainingAmount! : ((nextRentInvoiceList.first.originalAmount ?? 0) - (nextRentInvoiceList.first.paidAmount ?? 0)))}'
                    : 'N/A';
                final nextRentDueDate = nextRentInvoiceList.isNotEmpty
                    ? 'Due: ${_formatDateStr(nextRentInvoiceList.first.dueDate)}'
                    : 'Check invoices';

                return _buildMoneyBlock('NEXT RENT DUE', nextRentDueAmount, const Color(0xFFFFF1F2), const Color(0xFFE11D48), subtitle: nextRentDueDate);
              })()),
            ],
          ),
          const SizedBox(height: 24),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.person_outline, color: Color(0xFF9CA3AF), size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  children: [
                    const Text('An agent assigned to this unit:', style: TextStyle(color: Color(0xFF6B7280), fontSize: 13)),
                    const SizedBox(width: 8),
                    Text(_tenant!.agentName ?? 'None', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF111827))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 16,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('LEASE CONTRACT / AGREEMENT', style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF), fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    _tenant!.agreementFileName ?? 'No contract uploaded',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: _tenant!.agreementFileName != null ? const Color(0xFF111827) : const Color(0xFF9CA3AF),
                    ),
                  ),
                  if (_tenant!.agreementUploadedAt != null) ...[
                    const SizedBox(height: 2),
                    Text('Uploaded ${_formatDateStr(_tenant!.agreementUploadedAt)}', style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
                  ],
                ],
              ),
              if (_tenant!.agreementFileUrl != null)
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('View / Download'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF4B5563),
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLeaseDetailColumn(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF9CA3AF), fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: valueColor ?? const Color(0xFF111827))),
      ],
    );
  }

  Widget _buildMoneyBlock(String label, String value, Color bgColor, Color textColor, {String? subtitle}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 10, color: textColor.withOpacity(0.7), fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: textColor)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: TextStyle(fontSize: 11, color: textColor.withOpacity(0.8))),
          ]
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              height: 200,
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: const Center(
                child: Text('Chart Placeholder', style: TextStyle(color: Color(0xFF9CA3AF))),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Create Bill'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF43F5E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const RecordDirectPaymentScreen()));
                },
                icon: const Icon(Icons.payment, size: 16),
                label: const Text('Record Direct Payment'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyInvoicesSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                const Text('Monthly Invoices', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF111827))),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      height: 36,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search...',
                          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9CA3AF)),
                          prefixIcon: const Icon(Icons.search, size: 16, color: Color(0xFF9CA3AF)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.download, size: 16),
                      label: const Text('Export Data'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF43F5E),
                        side: const BorderSide(color: Color(0xFFF43F5E)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTab(0, 'Monthly Invoices'),
                _buildTab(1, 'Payment Records'),
                _buildTab(2, 'Direct Payments & Allocations'),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          Padding(
            padding: const EdgeInsets.all(24),
            child: _buildInvoicesTable(),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(int index, String title) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF6B7280),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildInvoicesTable() {
    if (_payments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24.0),
        child: Center(child: Text('No records found.', style: TextStyle(color: Color(0xFF6B7280)))),
      );
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _payments.isNotEmpty && _payments.first.createdAt != null
              ? 'Payment Records (${DateTime.tryParse(_payments.first.createdAt!)?.year ?? DateTime.now().year})'
              : 'Payment Records',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF111827)),
        ),
        const SizedBox(height: 16),
        ..._payments.map((p) => _buildInvoiceRow(p)),
      ],
    );
  }

  Widget _buildInvoiceRow(PaymentModel payment) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: Color(0xFFECFDF5), shape: BoxShape.circle),
            child: const Icon(Icons.receipt_long, color: Color(0xFF10B981), size: 16),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(payment.type ?? 'RENT - ${payment.paymentMethod}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF111827))),
                const SizedBox(height: 4),
                Text('Paid on: ${_formatDateStr(payment.createdAt)}', style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Rs. ${_formatNumber(payment.paidAmount ?? payment.originalAmount ?? 0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF111827))),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(payment.status == 'VERIFIED' ? Icons.check_circle : Icons.pending, size: 12, color: payment.status == 'VERIFIED' ? const Color(0xFF10B981) : const Color(0xFFF59E0B)),
                  const SizedBox(width: 4),
                  Text(payment.status ?? 'PENDING', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: payment.status == 'VERIFIED' ? const Color(0xFF10B981) : const Color(0xFFF59E0B))),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  Widget _buildDangerZone() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626)),
              SizedBox(width: 8),
              Text('Danger Zone', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFDC2626))),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Removing a tenant terminates their lease and marks this unit as available. Payment history is preserved.', style: TextStyle(color: Color(0xFFB91C1C), fontSize: 13)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Remove Tenant'),
          ),
        ],
      ),
    );
  }

  String _formatDateStr(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final d = DateTime.parse(dateStr);
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[d.month - 1]} ${d.day}, ${d.year}';
    } catch (_) {
      return dateStr;
    }
  }

  String _formatNumber(double number) {
    final parts = number.toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final result = StringBuffer();
    int count = 0;
    for (int i = intPart.length - 1; i >= 0; i--) {
      result.write(intPart[i]);
      count++;
      if (count == 3 && i > 0) {
        result.write(',');
      } else if (count > 3 && (count - 3) % 2 == 0 && i > 0) {
        result.write(',');
      }
    }
    final formattedInt = result.toString().split('').reversed.join();
    return '$formattedInt.$decPart';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Share Tenant Profile Sheet
// ─────────────────────────────────────────────────────────────────────────────

class _ShareTenantSheet extends StatefulWidget {
  final String tenantId;
  final String tenantName;
  final String? existingToken;
  final String Function(String token) buildPublicUrl;
  final ValueChanged<String?> onTokenUpdated;

  const _ShareTenantSheet({
    required this.tenantId,
    required this.tenantName,
    required this.existingToken,
    required this.buildPublicUrl,
    required this.onTokenUpdated,
  });

  @override
  State<_ShareTenantSheet> createState() => _ShareTenantSheetState();
}

class _ShareTenantSheetState extends State<_ShareTenantSheet> {
  String? _token;
  bool _isLoading = false;
  bool _copied = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _token = widget.existingToken;
    if (_token == null || _token!.isEmpty) {
      _generateToken();
    }
  }

  Future<void> _generateToken() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final token = await TenantService.regenerateSharingToken(widget.tenantId);
      if (!mounted) return;
      setState(() {
        _token = token;
        _isLoading = false;
      });
      widget.onTokenUpdated(token);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to generate link.';
        _isLoading = false;
      });
    }
  }

  Future<void> _revokeToken() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await TenantService.revokeSharingToken(widget.tenantId);
      if (!mounted) return;
      setState(() {
        _token = null;
        _isLoading = false;
      });
      widget.onTokenUpdated(null);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sharing link revoked successfully.'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to revoke link.';
        _isLoading = false;
      });
    }
  }

  void _copyToClipboard() {
    if (_token == null || _token!.isEmpty) return;
    Clipboard.setData(ClipboardData(text: widget.buildPublicUrl(_token!)));
    setState(() => _copied = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Link copied to clipboard!'),
        backgroundColor: Color(0xFF10B981),
        duration: Duration(seconds: 2),
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _shareViaWhatsApp() {
    if (_token == null || _token!.isEmpty) return;
    final url = widget.buildPublicUrl(_token!);
    final whatsappUrl = 'https://wa.me/?text=${Uri.encodeComponent('Check out this tenant profile: $url')}';
    launchUrl(Uri.parse(whatsappUrl), mode: LaunchMode.externalApplication);
  }

  void _shareViaViber() {
    if (_token == null || _token!.isEmpty) return;
    final url = widget.buildPublicUrl(_token!);
    final viberUrl = 'viber://forward?text=${Uri.encodeComponent('Check out this tenant profile: $url')}';
    launchUrl(Uri.parse(viberUrl), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final publicUrl = (_token != null && _token!.isNotEmpty) ? widget.buildPublicUrl(_token!) : '';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        left: 24,
        right: 24,
        top: 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Drag Handle ──
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Header ──
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.language, color: Color(0xFF10B981), size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Share Tenant Profile Link',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Create a secure, read-only public profile link for ${widget.tenantName}.',
                      style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3F4F6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.close, size: 18, color: Color(0xFF6B7280)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // ── Error ──
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_error!, style: const TextStyle(color: Color(0xFFEF4444), fontSize: 13)),
            ),
            const SizedBox(height: 16),
          ],

          // ── Loading state ──
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator(color: Color(0xFFE11D48))),
            )
          else if (_token != null && _token!.isNotEmpty) ...[
            // ── PUBLIC PROFILE LINK label ──
            const Text(
              'PUBLIC PROFILE LINK',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF6B7280), letterSpacing: 0.5),
            ),
            const SizedBox(height: 8),

            // ── Link + Copy button ──
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Text(
                      publicUrl,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF374151)),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  height: 46,
                  child: ElevatedButton.icon(
                    onPressed: _copyToClipboard,
                    icon: Icon(_copied ? Icons.check : Icons.copy, size: 16),
                    label: Text(_copied ? 'Copied' : 'Copy'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE11D48),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── SHARE DIRECTLY VIA label ──
            const Text(
              'SHARE DIRECTLY VIA',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF6B7280), letterSpacing: 0.5),
            ),
            const SizedBox(height: 12),

            // ── WhatsApp / Viber buttons ──
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareViaWhatsApp,
                    icon: const Icon(Icons.chat_bubble_outline, size: 18, color: Color(0xFF25D366)),
                    label: const Text('WhatsApp', style: TextStyle(fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF25D366),
                      side: const BorderSide(color: Color(0xFF25D366)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFFF0FDF4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _shareViaViber,
                    icon: const Icon(Icons.phone_in_talk, size: 18, color: Color(0xFF7360F2)),
                    label: const Text('Viber', style: TextStyle(fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7360F2),
                      side: const BorderSide(color: Color(0xFF7360F2)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFFF3E8FF),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // ── Regenerate / Revoke buttons ──
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _generateToken,
                    icon: const Icon(Icons.refresh, size: 18),
                    label: const Text('Regenerate Link', style: TextStyle(fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF374151),
                      side: const BorderSide(color: Color(0xFFE5E7EB)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _revokeToken,
                    icon: const Icon(Icons.delete_outline, size: 18, color: Color(0xFFEF4444)),
                    label: const Text('Revoke Sharing', style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFEF4444))),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFFECACA)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFFFFF1F2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
