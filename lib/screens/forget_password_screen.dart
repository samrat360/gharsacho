import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../core/api_exception.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State<ForgetPasswordScreen> createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  /// Current step: 0 = Email, 1 = OTP, 2 = New Password
  int _currentStep = 0;

  // ── Step 1: Request OTP ─────────────────────────────────────────────────

  Future<void> _handleSendOTP() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showSnackBar('Please enter your registered email', const Color(0xFFEF4444));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final message = await AuthService.requestPasswordOtp(email: email);
      if (!mounted) return;
      _showSnackBar(message, const Color(0xFF10B981));
      setState(() => _currentStep = 1);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message, const Color(0xFFEF4444));
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Connection error: $e', const Color(0xFFEF4444));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Step 2: Verify OTP ──────────────────────────────────────────────────

  Future<void> _handleVerifyOTP() async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty) {
      _showSnackBar('Please enter the OTP sent to your email', const Color(0xFFEF4444));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final message = await AuthService.verifyPasswordOtp(
        email: _emailController.text.trim(),
        otp: otp,
      );
      if (!mounted) return;
      _showSnackBar(message, const Color(0xFF10B981));
      setState(() => _currentStep = 2);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message, const Color(0xFFEF4444));
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Connection error: $e', const Color(0xFFEF4444));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ── Step 3: Reset Password ──────────────────────────────────────────────

  Future<void> _handleResetPassword() async {
    final newPassword = _newPasswordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar('Please fill in both password fields', const Color(0xFFEF4444));
      return;
    }
    if (newPassword != confirmPassword) {
      _showSnackBar('Passwords do not match', const Color(0xFFEF4444));
      return;
    }
    if (newPassword.length < 8) {
      _showSnackBar('Password must be at least 8 characters', const Color(0xFFEF4444));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final message = await AuthService.resetPassword(
        email: _emailController.text.trim(),
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      if (!mounted) return;
      _showSnackBar(message, const Color(0xFF10B981));

      // Return to login after a short delay
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) Navigator.pop(context);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showSnackBar(e.message, const Color(0xFFEF4444));
    } catch (e) {
      if (!mounted) return;
      _showSnackBar('Connection error: $e', const Color(0xFFEF4444));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF111827), size: 20),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() => _currentStep--);
            } else {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Centered Logo ──────────────────────────────────────────
                  Center(
                    child: Container(
                      width: 110,
                      height: 110,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFDE8E9),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              const Positioned(
                                top: 10,
                                child: Icon(
                                  Icons.roofing_rounded,
                                  color: Color(0xFFD81B60),
                                  size: 32,
                                ),
                              ),
                              Positioned(
                                top: 25,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B),
                                    borderRadius: BorderRadius.circular(1.5),
                                  ),
                                ),
                              ),
                              const Positioned(
                                bottom: 12,
                                child: Icon(
                                  Icons.vpn_key_rounded,
                                  color: Color(0xFFD81B60),
                                  size: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Brand Title ────────────────────────────────────────────
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Ghar',
                        style: TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Sacho',
                        style: TextStyle(
                          color: Color(0xFFD81B60),
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // ── Title ──────────────────────────────────────────────────
                  Text(
                    _currentStep == 0
                        ? 'Reset your\npassword'
                        : _currentStep == 1
                            ? 'Enter OTP'
                            : 'New password',
                    style: const TextStyle(
                      color: Color(0xFF111827),
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _currentStep == 0
                        ? 'Enter your registered email and we\'ll send you a one-time password.'
                        : _currentStep == 1
                            ? 'Enter the 6-digit OTP sent to ${_emailController.text.trim()}.'
                            : 'Create a strong new password for your account.',
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ── Step Progress ──────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFD81B60),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: _currentStep >= 1 ? const Color(0xFFD81B60) : const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: _currentStep >= 2 ? const Color(0xFFD81B60) : const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Email',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _currentStep == 0 ? const Color(0xFFD81B60) : const Color(0xFF9CA3AF))),
                      Text('OTP',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _currentStep == 1 ? const Color(0xFFD81B60) : const Color(0xFF9CA3AF))),
                      Text('New Password',
                          style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: _currentStep == 2 ? const Color(0xFFD81B60) : const Color(0xFF9CA3AF))),
                    ],
                  ),
                  const SizedBox(height: 36),

                  // ── Dynamic Form Content ───────────────────────────────────
                  if (_currentStep == 0) _buildEmailStep(),
                  if (_currentStep == 1) _buildOtpStep(),
                  if (_currentStep == 2) _buildResetStep(),

                  const SizedBox(height: 20),

                  // ── Back to Login ──────────────────────────────────────────
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFD81B60),
                      ),
                      child: const Text(
                        '← Back to Sign In',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Step Widgets ───────────────────────────────────────────────────────

  Widget _buildEmailStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'REGISTERED EMAIL',
          style: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(
            fontSize: 15,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w500,
          ),
          decoration: const InputDecoration(
            hintText: 'support@gharsacho.com',
          ),
        ),
        const SizedBox(height: 36),
        _buildActionButton('SEND OTP', _handleSendOTP),
      ],
    );
  }

  Widget _buildOtpStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'ONE-TIME PASSWORD',
          style: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _otpController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          style: const TextStyle(
            fontSize: 24,
            color: Color(0xFF111827),
            fontWeight: FontWeight.w700,
            letterSpacing: 8.0,
          ),
          textAlign: TextAlign.center,
          decoration: const InputDecoration(
            hintText: '• • • • • •',
            hintStyle: TextStyle(
              color: Color(0xFFD1D5DB),
              fontSize: 24,
              letterSpacing: 8.0,
            ),
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _isLoading ? null : _handleSendOTP,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFD81B60),
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Resend OTP',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 24),
        _buildActionButton('VERIFY OTP', _handleVerifyOTP),
      ],
    );
  }

  Widget _buildResetStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'NEW PASSWORD',
          style: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _newPasswordController,
          obscureText: _obscureNewPassword,
          obscuringCharacter: '•',
          style: const TextStyle(
            fontSize: 18,
            color: Color(0xFF111827),
            letterSpacing: 3.0,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: const TextStyle(
              color: Color(0xFFD1D5DB),
              fontSize: 18,
              letterSpacing: 3.0,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureNewPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: const Color(0xFF9CA3AF),
                size: 20,
              ),
              onPressed: () => setState(() => _obscureNewPassword = !_obscureNewPassword),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'CONFIRM PASSWORD',
          style: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _confirmPasswordController,
          obscureText: _obscureConfirmPassword,
          obscuringCharacter: '•',
          style: const TextStyle(
            fontSize: 18,
            color: Color(0xFF111827),
            letterSpacing: 3.0,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: const TextStyle(
              color: Color(0xFFD1D5DB),
              fontSize: 18,
              letterSpacing: 3.0,
            ),
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: const Color(0xFF9CA3AF),
                size: 20,
              ),
              onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
            ),
          ),
        ),
        const SizedBox(height: 36),
        _buildActionButton('RESET PASSWORD', _handleResetPassword),
      ],
    );
  }

  Widget _buildActionButton(String label, VoidCallback onPressed) {
    return SizedBox(
      height: 56,
      child: ElevatedButton(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD81B60),
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: const Color(0xFFD81B60).withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                ),
              ),
      ),
    );
  }
}
