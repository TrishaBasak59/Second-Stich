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
import '../../rental/data/rental_repository.dart';
import '../../repair/data/repair_repository.dart';
import '../../wishlist/data/wishlist_repository.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key, this.initialCategory});

  final String? initialCategory;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String _category = 'All';
  String _sort = 'featured';

  static const _categories = ['All', 'Dresses', 'Tops', 'Outerwear'];

  @override
  void initState() {
    super.initState();
    if (widget.initialCategory != null &&
        _categories.contains(widget.initialCategory)) {
      _category = widget.initialCategory!;
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _query = val.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final filter = RentalFilter(
      query: _query,
      category: _category,
      sort: _sort,
    );
    final rentalsAsync = ref.watch(rentalProductsProvider(filter));
    final servicesAsync = ref.watch(repairServicesProvider(_query));
    final wishlistAsync = ref.watch(wishlistProvider);
    final savedRentalIds = wishlistAsync.valueOrNull
            ?.where((w) => w.rentalProduct != null)
            .map((w) => w.rentalProduct!.id)
            .toSet() ??
        {};

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryText,
          onRefresh: () async {
            ref.invalidate(rentalProductsProvider(filter));
            ref.invalidate(repairServicesProvider(_query));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Explore', style: AppTypography.pageTitle(size: 24)),
                    Row(
                      children: [
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.tune_rounded, color: AppColors.primaryText),
                          color: AppColors.cardBackground,
                          onSelected: (val) => setState(() => _sort = val),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'featured', child: Text('Featured')),
                            PopupMenuItem(value: 'price_asc', child: Text('Price: Low to High')),
                            PopupMenuItem(value: 'price_desc', child: Text('Price: High to Low')),
                            PopupMenuItem(value: 'rating', child: Text('Top Rated')),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.favorite_border_rounded, color: AppColors.primaryText),
                          onPressed: () => context.go('/saved'),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SsSearchField(
                  controller: _searchCtrl,
                  hintText: 'Search clothes, styles or services',
                  onChanged: _onSearchChanged,
                ),
                const SizedBox(height: 16),
                Text('Browse by category', style: AppTypography.sectionTitle(size: 17)),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final cat in _categories)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: SsFilterChip(
                            label: cat,
                            selected: _category == cat,
                            unselectedColor: AppColors.cardBackground,
                            onTap: () => setState(() => _category = cat),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.push('/repair/services'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SsImage(
                              imagePath: 'assets/images/repair_atelier.jpg',
                              width: double.infinity,
                              height: 112,
                              borderRadius: 16,
                            ),
                            const SizedBox(height: 8),
                            Text('Clothing repair', style: AppTypography.cardTitle(size: 14)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.push('/rentals'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SsImage(
                              imagePath: 'assets/images/onboarding_3.jpg',
                              width: double.infinity,
                              height: 112,
                              borderRadius: 16,
                            ),
                            const SizedBox(height: 8),
                            Text('Rent a look', style: AppTypography.cardTitle(size: 14)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Repair Services matching search
                servicesAsync.when(
                  data: (services) {
                    if (services.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Repair services', style: AppTypography.sectionTitle(size: 17)),
                            GestureDetector(
                              onTap: () => context.push('/repair/services'),
                              child: Text('See all', style: AppTypography.caption(size: 11.5)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...services.take(3).map(
                              (s) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: GestureDetector(
                                  onTap: () => context.push('/repair/services/${s.id}'),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.cardBackground,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppColors.border),
                                    ),
                                    child: Row(
                                      children: [
                                        SsImage(
                                          imagePath: s.imageUrl,
                                          width: 64,
                                          height: 60,
                                          borderRadius: 12,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(s.title, style: AppTypography.cardTitle(size: 14)),
                                              const SizedBox(height: 2),
                                              Text(
                                                'From ৳${s.basePrice}',
                                                style: AppTypography.caption(size: 11.5),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const Icon(
                                          Icons.chevron_right_rounded,
                                          color: AppColors.secondaryText,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        const SizedBox(height: 12),
                      ],
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),

                Text('Popular this week', style: AppTypography.sectionTitle(size: 17)),
                const SizedBox(height: 12),
                rentalsAsync.when(
                  data: (products) {
                    if (products.isEmpty) {
                      return const SsEmptyState(
                        icon: Icons.checkroom_outlined,
                        title: 'No matching garments',
                        subtitle: 'Try clearing your filters or searching another occasion.',
                      );
                    }
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: products.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (_, index) {
                        final item = products[index];
                        return SsRentalGridCard(
                          title: item.title,
                          priceLabel: '৳${item.pricePerPeriod} / ${item.periodDays} days',
                          imagePath: item.primaryImage,
                          isSaved: savedRentalIds.contains(item.id),
                          onToggleSave: () async {
                            await ref.read(wishlistRepositoryProvider).toggleRental(item.id);
                            ref.invalidate(wishlistProvider);
                          },
                          onTap: () => context.push('/rentals/${item.id}'),
                        );
                      },
                    );
                  },
                  loading: () => const SsLoadingIndicator(message: 'Loading curated looks...'),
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
