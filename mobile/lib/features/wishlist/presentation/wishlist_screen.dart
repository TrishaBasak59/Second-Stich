import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_chips.dart';
import '../../../core/widgets/ss_states.dart';
import '../data/wishlist_repository.dart';

class WishlistScreen extends ConsumerStatefulWidget {
  const WishlistScreen({super.key});

  @override
  ConsumerState<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends ConsumerState<WishlistScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final wishlistAsync = ref.watch(wishlistProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryText,
          onRefresh: () async => ref.invalidate(wishlistProvider),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Saved items', style: AppTypography.pageTitle(size: 24)),
                    const SizedBox(width: 8),
                    const Icon(Icons.favorite_border_rounded, size: 22, color: AppColors.primaryText),
                  ],
                ),
                const SizedBox(height: 6),
                Text('Pieces you’ve had your eye on.', style: AppTypography.caption(size: 12.5)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (final label in ['All', 'Rental', 'Services'])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SsFilterChip(
                          label: label,
                          selected: _filter == label,
                          onTap: () => setState(() => _filter = label),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: wishlistAsync.when(
                    data: (items) {
                      final filtered = items.where((item) {
                        if (_filter == 'Rental') return item.itemType == 'rental';
                        if (_filter == 'Services') return item.itemType == 'service';
                        return true;
                      }).toList();

                      if (filtered.isEmpty) {
                        return SsEmptyState(
                          icon: Icons.favorite_border_rounded,
                          title: 'Your wardrobe wishlist is empty',
                          subtitle: 'Save rental looks and repair services to revisit them later.',
                          actionLabel: 'Browse collection',
                          onAction: () => context.go('/explore'),
                        );
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.only(bottom: 24),
                        itemCount: filtered.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (_, index) {
                          final item = filtered[index];
                          if (item.rentalProduct != null) {
                            final p = item.rentalProduct!;
                            return SsRentalGridCard(
                              title: p.title,
                              priceLabel: '৳${p.pricePerPeriod} / ${p.periodDays} days',
                              imagePath: p.primaryImage,
                              isSaved: true,
                              onToggleSave: () async {
                                await ref.read(wishlistRepositoryProvider).removeItem(item.id);
                                ref.invalidate(wishlistProvider);
                              },
                              onTap: () => context.push('/rentals/${p.id}'),
                            );
                          }
                          final s = item.repairService;
                          return SsRentalGridCard(
                            title: s?.title ?? 'Repair service',
                            priceLabel: 'From ৳${s?.basePrice ?? 0}',
                            imagePath: s?.imageUrl ?? 'assets/images/repair_atelier.jpg',
                            isSaved: true,
                            onToggleSave: () async {
                              await ref.read(wishlistRepositoryProvider).removeItem(item.id);
                              ref.invalidate(wishlistProvider);
                            },
                            onTap: () {
                              if (s != null) context.push('/repair/services/${s.id}');
                            },
                          );
                        },
                      );
                    },
                    loading: () => const SsLoadingIndicator(),
                    error: (err, _) => SsErrorState(
                      message: err.toString(),
                      onRetry: () => ref.invalidate(wishlistProvider),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
