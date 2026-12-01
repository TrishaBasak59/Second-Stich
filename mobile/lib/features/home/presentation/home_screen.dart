import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_chips.dart';
import '../../authentication/presentation/auth_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../../rental/data/rental_repository.dart';
import '../../repair/data/repair_repository.dart';
import '../../wishlist/data/wishlist_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth.user;
    final rentalsAsync = ref.watch(rentalProductsProvider(const RentalFilter()));
    final repairsAsync = ref.watch(repairOrdersProvider);
    final notificationsAsync = ref.watch(notificationsProvider);
    final wishlistAsync = ref.watch(wishlistProvider);

    final savedRentalIds = wishlistAsync.valueOrNull
            ?.where((w) => w.rentalProduct != null)
            .map((w) => w.rentalProduct!.id)
            .toSet() ??
        {};

    final unreadCount = notificationsAsync.valueOrNull?.unreadCount ?? 0;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryText,
          onRefresh: () async {
            ref.invalidate(rentalProductsProvider(const RentalFilter()));
            ref.invalidate(repairOrdersProvider);
            ref.invalidate(notificationsProvider);
            ref.invalidate(wishlistProvider);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar matching Figma 01
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('secondstitch', style: AppTypography.brandWordmark(size: 21)),
                        Text(
                          'GIVE YOUR CLOTHES A SECOND LIFE',
                          style: AppTypography.brandTagline(size: 8),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => context.push('/notifications'),
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Icon(
                                Icons.notifications_none_rounded,
                                color: AppColors.primaryText,
                                size: 24,
                              ),
                              if (unreadCount > 0)
                                Positioned(
                                  right: -1,
                                  top: -1,
                                  child: Container(
                                    width: 9,
                                    height: 9,
                                    decoration: const BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => context.go('/profile'),
                          child: CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.secondaryBackground,
                            child: user != null && user.avatarUrl.isNotEmpty
                                ? ClipOval(
                                    child: SsImage(
                                      imagePath: user.avatarUrl,
                                      width: 40,
                                      height: 40,
                                      borderRadius: 20,
                                    ),
                                  )
                                : Text(
                                    user?.initials ?? 'S',
                                    style: AppTypography.cardTitle(size: 13),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${_greeting()}, ${user?.firstName ?? 'there'}',
                  style: AppTypography.caption(size: 12.5, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 12),

                // Editorial Hero Card matching Figma 01
                Container(
                  height: 256,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    color: AppColors.secondaryBackground,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const SsImage(
                        imagePath: 'assets/images/hero_editorial.jpg',
                        borderRadius: 22,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.primaryBackground.withValues(alpha: 0.25),
                              AppColors.primaryBackground.withValues(alpha: 0.88),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const SsPillBadge(
                              label: 'CONSCIOUS WARDROBE',
                              backgroundColor: AppColors.primaryBackground,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Wear it longer.\nLove it again.',
                              style: AppTypography.editorialDisplay(size: 29),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Thoughtful repairs and occasionwear, all in one place.',
                              style: AppTypography.body(size: 12),
                            ),
                            const SizedBox(height: 14),
                            SsPrimaryButton(
                              label: 'Explore services',
                              height: 48,
                              onPressed: () => context.go('/explore'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                Text('What would you like to do?', style: AppTypography.sectionTitle(size: 18)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ActionTile(
                        imagePath: 'assets/images/repair_atelier.jpg',
                        title: 'Repair & care',
                        subtitle: 'Give a favourite piece a fresh start.',
                        ctaLabel: 'Book a repair →',
                        onTap: () => context.push('/repair/book'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ActionTile(
                        imagePath: 'assets/images/onboarding_3.jpg',
                        title: 'Rent a look',
                        subtitle: 'Find something special for your next moment.',
                        ctaLabel: 'Explore rental →',
                        onTap: () => context.push('/rentals'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Popular Categories
                Text('Popular categories', style: AppTypography.sectionTitle(size: 18)),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in ['Dresses', 'Tops', 'Outerwear', 'Tailoring', 'Mending'])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: SsFilterChip(
                            label: cat,
                            selected: false,
                            unselectedColor: AppColors.cardBackground,
                            onTap: () => context.go('/explore?category=$cat'),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Featured / Recommended rentals
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Recommended for you', style: AppTypography.sectionTitle(size: 18)),
                    GestureDetector(
                      onTap: () => context.push('/rentals'),
                      child: Text('See all', style: AppTypography.caption(size: 11.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                rentalsAsync.when(
                  data: (items) {
                    final featured = items.take(4).toList();
                    return SizedBox(
                      height: 238,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: featured.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, index) {
                          final item = featured[index];
                          return SizedBox(
                            width: 164,
                            child: SsRentalGridCard(
                              title: item.title,
                              priceLabel: '৳${item.pricePerPeriod} / ${item.periodDays} days',
                              imagePath: item.primaryImage,
                              isSaved: savedRentalIds.contains(item.id),
                              onToggleSave: () async {
                                await ref
                                    .read(wishlistRepositoryProvider)
                                    .toggleRental(item.id);
                                ref.invalidate(wishlistProvider);
                              },
                              onTap: () => context.push('/rentals/${item.id}'),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const SizedBox(
                    height: 160,
                    child: Center(child: CircularProgressIndicator(color: AppColors.primaryText)),
                  ),
                  error: (_, _) => Text(
                    'Unable to load featured pieces.',
                    style: AppTypography.caption(),
                  ),
                ),
                const SizedBox(height: 22),

                // Loved by the community + Recent Activity
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Loved by the community', style: AppTypography.sectionTitle(size: 18)),
                    GestureDetector(
                      onTap: () => context.push('/repair/services'),
                      child: Text('See all', style: AppTypography.caption(size: 11.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => context.push('/repair/services'),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const SsImage(
                          imagePath: 'assets/images/repair_detail.jpg',
                          width: 100,
                          height: 92,
                          borderRadius: 14,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SsPillBadge(label: 'TAILOR PICK', fontSize: 10),
                              const SizedBox(height: 8),
                              Text(
                                'The art of keeping clothes in circulation',
                                style: AppTypography.cardTitle(size: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Explore our artisan repair services →',
                                style: AppTypography.caption(size: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Recent activity if user has orders
                repairsAsync.when(
                  data: (orders) {
                    if (orders.isEmpty) return const SizedBox.shrink();
                    final latest = orders.first;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Recent activity', style: AppTypography.sectionTitle(size: 18)),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => context.push('/repairs/${latest.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.softBackground,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                SsImage(
                                  imagePath: latest.serviceImageUrl,
                                  width: 52,
                                  height: 52,
                                  borderRadius: 12,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Repair · ${latest.garmentTitle}',
                                        style: AppTypography.cardTitle(size: 13.5),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Order #${latest.orderCode} · ${latest.status}',
                                        style: AppTypography.caption(size: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right_rounded, color: AppColors.primaryText),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.onTap,
  });

  final String imagePath;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SsImage(
              imagePath: imagePath,
              width: double.infinity,
              height: 96,
              borderRadius: 14,
            ),
            const SizedBox(height: 10),
            Text(title, style: AppTypography.cardTitle(size: 15)),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: AppTypography.caption(size: 10.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              ctaLabel,
              style: AppTypography.caption(size: 11, color: AppColors.primaryText)
                  .copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
