import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../authentication/presentation/auth_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign out?', style: AppTypography.sectionTitle(size: 18)),
        content: Text(
          'You will need to sign back in to manage bookings and saved items.',
          style: AppTypography.body(size: 13, color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: AppTypography.caption()),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Sign out',
              style: AppTypography.cardTitle(size: 13).copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authControllerProvider.notifier).logout();
      if (context.mounted) context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('My profile', style: AppTypography.pageTitle(size: 24)),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined, color: AppColors.primaryText),
                    onPressed: () => context.push('/profile/privacy'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: AppColors.secondaryBackground,
                    child: user != null && user.avatarUrl.isNotEmpty
                        ? ClipOval(
                            child: SsImage(
                              imagePath: user.avatarUrl,
                              width: 68,
                              height: 68,
                              borderRadius: 34,
                            ),
                          )
                        : Text(
                            user?.initials ?? 'S',
                            style: AppTypography.sectionTitle(size: 20),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.fullName ?? 'Guest', style: AppTypography.sectionTitle(size: 17)),
                        const SizedBox(height: 3),
                        Text(user?.email ?? '', style: AppTypography.caption(size: 11.5)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              _ProfileMenuRow(
                icon: Icons.person_outline_rounded,
                title: 'Personal information',
                subtitle: 'Edit your details',
                onTap: () => context.push('/profile/edit'),
              ),
              _ProfileMenuRow(
                icon: Icons.location_on_outlined,
                title: 'Saved addresses',
                subtitle: 'Manage pickup and delivery',
                onTap: () => context.push('/profile/addresses'),
              ),
              _ProfileMenuRow(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Payment methods',
                subtitle: 'Manage payment options',
                onTap: () => context.push('/profile/payments'),
              ),
              _ProfileMenuRow(
                icon: Icons.receipt_long_outlined,
                title: 'My orders',
                subtitle: 'Track repairs and rentals',
                onTap: () => context.go('/orders'),
              ),
              _ProfileMenuRow(
                icon: Icons.notifications_none_rounded,
                title: 'Notifications',
                subtitle: 'Your latest updates',
                onTap: () => context.push('/notifications'),
              ),
              _ProfileMenuRow(
                icon: Icons.help_outline_rounded,
                title: 'Help & support',
                subtitle: 'We’re here to help',
                onTap: () => context.push('/support'),
              ),
              _ProfileMenuRow(
                icon: Icons.lock_outline_rounded,
                title: 'Privacy & security',
                subtitle: 'Your account and data',
                onTap: () => context.push('/profile/privacy'),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => _confirmSignOut(context, ref),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Sign out',
                    style: AppTypography.cardTitle(size: 13).copyWith(color: AppColors.error),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.softBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 19, color: AppColors.primaryText),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.cardTitle(size: 13.5)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppTypography.caption(size: 10.5)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.secondaryText),
          ],
        ),
      ),
    );
  }
}
