import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_chips.dart';
import '../../../core/widgets/ss_states.dart';
import '../../../shared/models/rental_models.dart';
import '../../checkout/presentation/checkout_screen.dart';
import '../../wishlist/data/wishlist_repository.dart';
import '../data/rental_repository.dart';

final singleRentalProvider =
    FutureProvider.family<RentalProductModel, String>((ref, id) async {
  return ref.watch(rentalRepositoryProvider).getRentalById(id);
});

class RentalDetailScreen extends ConsumerStatefulWidget {
  const RentalDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<RentalDetailScreen> createState() => _RentalDetailScreenState();
}

class _RentalDetailScreenState extends ConsumerState<RentalDetailScreen> {
  int _imageIndex = 0;
  String? _selectedSize;
  DateTime? _startDate;
  DateTime? _endDate;
  RentalAvailabilityResult? _availability;
  bool _checking = false;

  Future<void> _pickStartDate(RentalProductModel product) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now.add(const Duration(days: 2)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 120)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.primaryText,
            onPrimary: Colors.white,
            surface: AppColors.cardBackground,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        _endDate = picked.add(Duration(days: product.periodDays));
        _availability = null;
      });
    }
  }

  Future<void> _pickEndDate() async {
    final base = _startDate ?? DateTime.now().add(const Duration(days: 2));
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? base.add(const Duration(days: 3)),
      firstDate: base,
      lastDate: base.add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
        _availability = null;
      });
    }
  }

  Future<void> _checkAvailability(RentalProductModel product) async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select start and return dates')),
      );
      return;
    }
    final size = _selectedSize ?? product.sizes.first;
    setState(() => _checking = true);
    try {
      final result = await ref.read(rentalRepositoryProvider).checkAvailability(
            productId: product.id,
            size: size,
            startDate: _startDate!,
            endDate: _endDate!,
          );
      if (!mounted) return;
      setState(() => _availability = result);
      if (!result.available) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This garment is booked for those dates. Please pick another date range.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(singleRentalProvider(widget.productId));
    final wishlistAsync = ref.watch(wishlistProvider);
    final isSaved = wishlistAsync.valueOrNull
            ?.any((w) => w.rentalProduct?.id == widget.productId) ??
        false;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: productAsync.when(
          data: (product) {
            final activeSize = _selectedSize ?? product.sizes.first;
            final images = product.images.isNotEmpty
                ? product.images
                : ['assets/images/rental_wool_scarf.jpg'];

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SsBackHeader(
                    title: 'Back',
                    trailing: IconButton(
                      icon: Icon(
                        isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        color: isSaved ? AppColors.error : AppColors.primaryText,
                      ),
                      onPressed: () async {
                        await ref.read(wishlistRepositoryProvider).toggleRental(product.id);
                        ref.invalidate(wishlistProvider);
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 328,
                    child: PageView.builder(
                      itemCount: images.length,
                      onPageChanged: (i) => setState(() => _imageIndex = i),
                      itemBuilder: (_, idx) => SsImage(
                        imagePath: images[idx],
                        width: double.infinity,
                        height: 328,
                        borderRadius: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(images.length, (i) {
                      final active = i == _imageIndex;
                      return Container(
                        width: active ? 8 : 6,
                        height: active ? 8 : 6,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active ? AppColors.primaryText : AppColors.accent.withValues(alpha: 0.45),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          product.title,
                          style: AppTypography.editorialDisplay(size: 26),
                        ),
                      ),
                      const SizedBox(width: 8),
                      SsPillBadge(label: product.condition),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.description,
                    style: AppTypography.body(size: 12.5, color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 14),

                  // Price Card matching Figma 04
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('RENTAL PRICE', style: AppTypography.pill(size: 9.5, color: AppColors.secondaryText)),
                        const SizedBox(height: 4),
                        Text('৳${product.pricePerPeriod}', style: AppTypography.sectionTitle(size: 23)),
                        const SizedBox(height: 4),
                        Text(
                          '${product.periodDays} days  ·  Cleaning included  ·  Refundable deposit ৳${product.securityDeposit}',
                          style: AppTypography.caption(size: 10.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Size Selection
                  Text('Select size', style: AppTypography.cardTitle(size: 14)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: product.sizes.map((size) {
                      return SsFilterChip(
                        label: size,
                        selected: activeSize == size,
                        unselectedColor: AppColors.cardBackground,
                        onTap: () => setState(() {
                          _selectedSize = size;
                          _availability = null;
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  Text('Select rental dates', style: AppTypography.cardTitle(size: 14)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _DateCard(
                          label: 'Start date',
                          value: _startDate == null
                              ? 'Choose date ›'
                              : DateFormat.MMMd().format(_startDate!),
                          onTap: () => _pickStartDate(product),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: _DateCard(
                          label: 'Return date',
                          value: _endDate == null
                              ? 'Choose date ›'
                              : DateFormat.MMMd().format(_endDate!),
                          onTap: _pickEndDate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (_availability != null && _availability!.available) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softBackground,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline_rounded,
                              color: AppColors.success, size: 20),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Available for ${_availability!.durationDays} days · Subtotal ৳${_availability!.rentalSubtotal} + Delivery ৳${_availability!.deliveryFee}',
                              style: AppTypography.body(size: 12.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    SsPrimaryButton(
                      label: 'Proceed to booking · ৳${_availability!.totalAmount}',
                      onPressed: () {
                        context.push(
                          '/checkout',
                          extra: CheckoutPayload.rental(
                            product: product,
                            size: activeSize,
                            startDate: _startDate!,
                            endDate: _endDate!,
                            availability: _availability!,
                          ),
                        );
                      },
                    ),
                  ] else
                    SsPrimaryButton(
                      label: 'Check availability',
                      isLoading: _checking,
                      onPressed: () => _checkAvailability(product),
                    ),

                  const SizedBox(height: 16),
                  Text('Care & return policy', style: AppTypography.cardTitle(size: 14)),
                  const SizedBox(height: 6),
                  Text(product.careNotes, style: AppTypography.caption(size: 12)),
                ],
              ),
            );
          },
          loading: () => const SsLoadingIndicator(),
          error: (err, _) => SsErrorState(
            message: err.toString(),
            onRetry: () => ref.invalidate(singleRentalProvider(widget.productId)),
          ),
        ),
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.caption(size: 10)),
            const SizedBox(height: 4),
            Text(value, style: AppTypography.cardTitle(size: 12.5)),
          ],
        ),
      ),
    );
  }
}
