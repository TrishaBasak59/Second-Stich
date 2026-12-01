import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_chips.dart';
import '../../../core/widgets/ss_inputs.dart';
import '../../../core/widgets/ss_states.dart';
import '../../wishlist/data/wishlist_repository.dart';
import '../data/rental_repository.dart';

class RentalDiscoveryScreen extends ConsumerStatefulWidget {
  const RentalDiscoveryScreen({super.key});

  @override
  ConsumerState<RentalDiscoveryScreen> createState() => _RentalDiscoveryScreenState();
}

class _RentalDiscoveryScreenState extends ConsumerState<RentalDiscoveryScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String _occasion = 'All';

  static const _occasions = ['All', 'Wedding', 'Workwear', 'Evening'];

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = RentalFilter(query: _query, occasion: _occasion);
    final rentalsAsync = ref.watch(rentalProductsProvider(filter));
    final wishlistAsync = ref.watch(wishlistProvider);
    final savedIds = wishlistAsync.valueOrNull
            ?.where((w) => w.rentalProduct != null)
            .map((w) => w.rentalProduct!.id)
            .toSet() ??
        {};

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryText,
          onRefresh: () async => ref.invalidate(rentalProductsProvider(filter)),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SsBackHeader(
                  title: 'secondstitch',
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite_border_rounded, color: AppColors.primaryText),
                    onPressed: () => context.go('/saved'),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Find your next\nfavourite look.',
                  style: AppTypography.editorialDisplay(size: 31),
                ),
                const SizedBox(height: 14),
                SsSearchField(
                  controller: _searchCtrl,
                  hintText: 'Search styles, occasions...',
                  onChanged: (val) {
                    _debounce?.cancel();
                    _debounce = Timer(const Duration(milliseconds: 280), () {
                      if (mounted) setState(() => _query = val.trim());
                    });
                  },
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _occasions.map((occ) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SsFilterChip(
                          label: occ,
                          selected: _occasion == occ,
                          unselectedColor: AppColors.cardBackground,
                          onTap: () => setState(() => _occasion = occ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Occasion Edit Editorial Banner matching Figma 03
                Container(
                  height: 176,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: AppColors.secondaryBackground,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const SsImage(
                        imagePath: 'assets/images/onboarding_3.jpg',
                        borderRadius: 20,
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.primaryBackground.withValues(alpha: 0.2),
                              AppColors.primaryBackground.withValues(alpha: 0.88),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            const SsPillBadge(
                              label: 'THE OCCASION EDIT',
                              backgroundColor: AppColors.softBackground,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'A little something\nfor the big moments.',
                              style: AppTypography.editorialDisplay(size: 24),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Explore curated looks →',
                              style: AppTypography.caption(size: 11, color: AppColors.primaryText)
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Curated for you', style: AppTypography.sectionTitle(size: 18)),
                    GestureDetector(
                      onTap: () => setState(() {
                        _occasion = 'All';
                        _query = '';
                        _searchCtrl.clear();
                      }),
                      child: Text('See all', style: AppTypography.caption(size: 11.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                rentalsAsync.when(
                  data: (items) {
                    if (items.isEmpty) {
                      return const SsEmptyState(
                        icon: Icons.checkroom_outlined,
                        title: 'No garments in this filter',
                        subtitle: 'Try selecting All occasions or a different search term.',
                      );
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: items.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (_, index) {
                        final item = items[index];
                        return SsRentalGridCard(
                          title: item.title,
                          priceLabel: '৳${item.pricePerPeriod} / ${item.periodDays} days',
                          imagePath: item.primaryImage,
                          isSaved: savedIds.contains(item.id),
                          onToggleSave: () async {
                            await ref.read(wishlistRepositoryProvider).toggleRental(item.id);
                            ref.invalidate(wishlistProvider);
                          },
                          onTap: () => context.push('/rentals/${item.id}'),
                        );
                      },
                    );
                  },
                  loading: () => const SsLoadingIndicator(),
                  error: (err, _) => SsErrorState(
                    message: err.toString(),
                    onRetry: () => ref.invalidate(rentalProductsProvider(filter)),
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
