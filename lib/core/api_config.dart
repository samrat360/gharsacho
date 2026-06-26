/// Central API configuration for the GharSacho app.
class ApiConfig {
  /// Base URL for all API requests.
  /// Change this to your staging/production URL.
  static const String baseUrl = 'https://test.bharosanetwork.com';

  /// Default request timeout.
  static const Duration timeout = Duration(seconds: 30);

  /// API version prefix.
  static const String apiPrefix = '/api/v1';

  // ── Auth endpoints ──────────────────────────────────────────────────────
  static const String login = '$apiPrefix/auth/login';
  static const String signup = '$apiPrefix/auth/signup';
  static const String me = '$apiPrefix/auth/me';
  static const String forgotPasswordRequestOtp = '$apiPrefix/auth/forgot-password/request-otp';
  static const String forgotPasswordVerifyOtp = '$apiPrefix/auth/forgot-password/verify-otp';
  static const String forgotPasswordReset = '$apiPrefix/auth/forgot-password/reset';

  // ── Landlord endpoints ──────────────────────────────────────────────────
  static const String landlordDashboardStats = '$apiPrefix/landlord/dashboard-stats';
  static const String landlordTenants = '$apiPrefix/landlord/tenants';
  static const String landlordChangePassword = '$apiPrefix/landlord/change-password';
  static const String landlordProfile = '$apiPrefix/landlord/profile';
  static const String landlordBanking = '$apiPrefix/landlord/banking';
  static const String landlordDeleteAccount = '$apiPrefix/landlord/delete-account';

  // ── Properties endpoints ────────────────────────────────────────────────
  static const String properties = '$apiPrefix/properties';
  static String propertyById(String id) => '$apiPrefix/properties/$id';
  static String assignAgentToUnit(String unitId) => '$apiPrefix/properties/units/$unitId/assign-agent';

  // ── Tenants endpoints ───────────────────────────────────────────────────
  static const String tenants = '$apiPrefix/tenants';
  static const String availableUnits = '$apiPrefix/tenants/available-units';
  static String tenantById(String id) => '$apiPrefix/tenants/$id';
  static String tenantShareToken(String id) => '$apiPrefix/tenants/$id/share-token';
  static String publicTenantProfile(String token) => '$apiPrefix/tenants/public/$token';

  // ── Payments endpoints ──────────────────────────────────────────────────
  static const String payments = '$apiPrefix/payments';
  static const String directPayment = '$apiPrefix/payments/direct';
  static const String multiMonthBill = '$apiPrefix/payments/multi-month';
  static const String paymentScheduleGenerate = '$apiPrefix/payments/schedule/generate';
  static const String bulkUploadPayments = '$apiPrefix/payments/bulk-upload';
  static String paymentById(String id) => '$apiPrefix/payments/$id';
  static String unpaidInvoices(String tenantId) => '$apiPrefix/payments/unpaid/$tenantId';
  static String tenantArrears(String tenantId) => '$apiPrefix/payments/arrears/$tenantId';
  static String tenantDueSchedule(String tenantId) => '$apiPrefix/payments/schedule/$tenantId';
  static String publicPaymentReceipt(String id) => '$apiPrefix/payments/public/$id';
  static String submitPaymentProof(String id) => '$apiPrefix/payments/public/$id/submit-proof';

  // ── Contracts endpoints ─────────────────────────────────────────────────
  static const String landlordContracts = '$apiPrefix/contracts/landlords';
  static String verifyContract(String id) => '$apiPrefix/contracts/landlords/$id/verify';
  static String deleteLandlordContract(String id) => '$apiPrefix/contracts/landlords/$id';
  static const String agentContracts = '$apiPrefix/contracts/agents';
  static String downloadAgentContract(String id) => '$apiPrefix/contracts/agents/$id/download';
  static String signAgentContract(String id) => '$apiPrefix/contracts/agents/$id/sign';
  static String submitAgentContract(String id) => '$apiPrefix/contracts/agents/$id/submit';
  static String rejectAgentContract(String id) => '$apiPrefix/contracts/agents/$id/reject';
  static String deleteAgentContract(String id) => '$apiPrefix/contracts/agents/$id';

  // ── Partnerships endpoints ──────────────────────────────────────────────
  static const String agentPartnerships = '$apiPrefix/partnerships/agents';
  static const String landlordPartnerships = '$apiPrefix/partnerships/landlords';
  static String updatePartnershipStatus(String id) => '$apiPrefix/partnerships/landlords/$id';
  static String deleteAgentPartnership(String id) => '$apiPrefix/partnerships/agents/$id';
  static String deleteLandlordPartnership(String id) => '$apiPrefix/partnerships/landlords/$id';

  // ── Agents endpoints ────────────────────────────────────────────────────
  static const String agents = '$apiPrefix/agents';
  static const String agentDashboardStats = '$apiPrefix/agents/dashboard-stats';
  static const String agentAssignedLandlords = '$apiPrefix/agents/assigned-landlords';
  static const String agentRequests = '$apiPrefix/agents/requests';
  static const String agentNotifications = '$apiPrefix/agents/notifications';
  static const String agentMarkAllNotificationsRead = '$apiPrefix/agents/notifications/mark-all-read';
  static String agentToggleNotificationRead(String id) => '$apiPrefix/agents/notifications/$id/toggle-read';
  static String agentDeleteNotification(String id) => '$apiPrefix/agents/notifications/$id';
  static const String agentProfile = '$apiPrefix/agents/profile';
  static const String agentBanking = '$apiPrefix/agents/banking';
  static const String agentChangePassword = '$apiPrefix/agents/change-password';
  static const String agentDeleteAccount = '$apiPrefix/agents/delete-account';

  // ── Commissions endpoints ───────────────────────────────────────────────
  static const String agentCommissions = '$apiPrefix/commissions/agents';
  static const String landlordCommissions = '$apiPrefix/commissions/landlords';
  static String payCommission(String id) => '$apiPrefix/commissions/pay/$id';
  static String verifyCommission(String id) => '$apiPrefix/commissions/verify/$id';

  // ── Notifications endpoints ─────────────────────────────────────────────
  static const String notifications = '$apiPrefix/notifications/me';
  static const String markAllNotificationsRead = '$apiPrefix/notifications/mark-all-read';
  static const String clearAllNotifications = '$apiPrefix/notifications/clear-all';
  static String markNotificationRead(String id) => '$apiPrefix/notifications/$id/read';
  static String deleteNotification(String id) => '$apiPrefix/notifications/$id';

  // ── Subscriptions endpoints ─────────────────────────────────────────────
  static const String subscriptionPlans = '$apiPrefix/subscriptions/plans';
  static const String subscriptionRequest = '$apiPrefix/subscriptions/request';
  static const String subscriptionQueue = '$apiPrefix/subscriptions/queue';
  static const String subscriptionCancelQueued = '$apiPrefix/subscriptions/cancel-queued';
  static const String subscriptionMyStatus = '$apiPrefix/subscriptions/my-status';
  static const String subscriptionMyHistory = '$apiPrefix/subscriptions/my-history';
  static const String subscriptionPaymentSettings = '$apiPrefix/subscriptions/payment-settings';

  // ── Assets endpoint ─────────────────────────────────────────────────────
  static String assetByKey(String key) => '$apiPrefix/assets/$key';
}
