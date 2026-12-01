import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_inputs.dart';
import '../data/auth_repository.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();

  int _step = 0; // 0: email, 1: OTP verification, 2: new password
  bool _busy = false;
  String? _devOtpHint;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _otpCtrl.dispose();
    _newPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    final email = _emailCtrl.text.trim();
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final preview = await ref.read(authRepositoryProvider).requestPasswordResetOtp(email);
      if (!mounted) return;
      setState(() {
        _devOtpHint = preview;
        _step = 1;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyOtp() async {
    if (_otpCtrl.text.trim().length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 6-digit verification code')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).verifyOtp(
            email: _emailCtrl.text.trim(),
            otp: _otpCtrl.text.trim(),
          );
      if (!mounted) return;
      setState(() => _step = 2);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_newPassCtrl.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 8 characters')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(authRepositoryProvider).resetPassword(
            email: _emailCtrl.text.trim(),
            otp: _otpCtrl.text.trim(),
            newPassword: _newPassCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated. Please sign in.')),
      );
      context.go('/login');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SsBackHeader(title: 'Reset password'),
              const SizedBox(height: 16),
              Text(
                _step == 0
                    ? 'Forgot your password?'
                    : _step == 1
                        ? 'Verify your code.'
                        : 'Set a new password.',
                style: AppTypography.editorialDisplay(size: 30),
              ),
              const SizedBox(height: 8),
              Text(
                _step == 0
                    ? 'Enter your email address and we will issue a 6-digit verification code.'
                    : _step == 1
                        ? 'Enter the 6-digit code sent for ${_emailCtrl.text.trim()}.'
                        : 'Choose a strong password for your SecondStitch account.',
                style: AppTypography.caption(size: 12.5),
              ),
              if (_devOtpHint != null && _step == 1) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.softBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    'Development OTP preview: $_devOtpHint (configure SMTP/SMS provider for production delivery)',
                    style: AppTypography.caption(size: 11, color: AppColors.primaryText),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              if (_step == 0) ...[
                SsTextField(
                  label: 'Email address',
                  controller: _emailCtrl,
                  hintText: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 20),
                SsPrimaryButton(
                  label: 'Send verification code',
                  isLoading: _busy,
                  onPressed: _sendOtp,
                ),
              ] else if (_step == 1) ...[
                SsTextField(
                  label: '6-digit verification code',
                  controller: _otpCtrl,
                  hintText: '000000',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                SsPrimaryButton(
                  label: 'Verify code',
                  isLoading: _busy,
                  onPressed: _verifyOtp,
                ),
              ] else ...[
                SsTextField(
                  label: 'New password',
                  controller: _newPassCtrl,
                  hintText: 'Minimum 8 characters',
                  obscureText: true,
                ),
                const SizedBox(height: 20),
                SsPrimaryButton(
                  label: 'Update password',
                  isLoading: _busy,
                  onPressed: _resetPassword,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
