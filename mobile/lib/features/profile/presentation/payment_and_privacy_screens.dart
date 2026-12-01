import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_chips.dart';
import '../../../core/widgets/ss_inputs.dart';
import '../data/profile_repository.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SsBackHeader(title: 'Payment methods'),
              const SizedBox(height: 14),
              Text(
                'Available payment options for Bangladesh orders.',
                style: AppTypography.caption(size: 12.5),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.primaryText, width: 1.2),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.payments_outlined, color: AppColors.primaryText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cash on Pickup / Delivery', style: AppTypography.cardTitle(size: 14)),
                          const SizedBox(height: 2),
                          Text(
                            'Pay directly in BDT (৳) when our courier arrives.',
                            style: AppTypography.caption(size: 11.5),
                          ),
                        ],
                      ),
                    ),
                    const SsPillBadge(label: 'ACTIVE', fontSize: 9.5),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softBackground,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_outlined, color: AppColors.secondaryText),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('bKash, Nagad & Cards', style: AppTypography.cardTitle(size: 14)),
                          const SizedBox(height: 2),
                          Text(
                            'Online payment gateway integration is planned for the next release and is not yet active.',
                            style: AppTypography.caption(size: 11.5),
                          ),
                        ],
                      ),
                    ),
                    const SsPillBadge(label: 'COMING SOON', fontSize: 9.5),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PrivacySecurityScreen extends ConsumerStatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  ConsumerState<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends ConsumerState<PrivacySecurityScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (_newCtrl.text.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('New password must be at least 8 characters')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).changePassword(
            currentPassword: _currentCtrl.text,
            newPassword: _newCtrl.text,
          );
      _currentCtrl.clear();
      _newCtrl.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password updated successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SsBackHeader(title: 'Privacy & security'),
              const SizedBox(height: 16),
              Text('Change password', style: AppTypography.sectionTitle(size: 17)),
              const SizedBox(height: 12),
              SsTextField(
                label: 'Current password',
                controller: _currentCtrl,
                obscureText: true,
              ),
              const SizedBox(height: 12),
              SsTextField(
                label: 'New password',
                controller: _newCtrl,
                obscureText: true,
                hintText: 'Minimum 8 characters',
              ),
              const SizedBox(height: 18),
              SsPrimaryButton(
                label: 'Update password',
                isLoading: _saving,
                onPressed: _updatePassword,
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.softBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'Your authentication tokens are encrypted on-device using Flutter Secure Storage, and all passwords are hashed with bcrypt on the server.',
                  style: AppTypography.caption(size: 11.5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
