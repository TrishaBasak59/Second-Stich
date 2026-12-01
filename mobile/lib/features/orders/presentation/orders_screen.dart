import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_chips.dart';
import '../../../core/widgets/ss_inputs.dart';
import '../../../core/widgets/ss_states.dart';
import '../../../shared/models/rental_models.dart';
import '../../rental/data/rental_repository.dart';
import '../../repair/data/repair_repository.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  String _tab = 'All';
  bool _showSearch = false;
  final _searchCtrl = TextEditingController();

  static const _tabs = ['All', 'Repairs', 'Rentals', 'Active', 'Completed', 'Cancelled'];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showRentalDetailSheet(RentalBookingModel booking) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Rental #${booking.bookingCode}', style: AppTypography.sectionTitle(size: 18)),
                SsPillBadge(label: booking.status.toUpperCase()),
              ],
            ),
            const SizedBox(height: 12),
            Text(booking.productTitle, style: AppTypography.cardTitle(size: 15)),
            const SizedBox(height: 4),
            Text(
              'Size ${booking.size} · ${DateFormat.MMMd().format(booking.startDate)} – ${DateFormat.MMMd().format(booking.endDate)}',
              style: AppTypography.caption(size: 12),
            ),
            const SizedBox(height: 10),
            Text('Delivery address: ${booking.deliveryAddressSummary}',
                style: AppTypography.body(size: 12.5)),
            const SizedBox(height: 8),
            Text('Total: ৳${booking.totalAmount} (Cash on Delivery)',
                style: AppTypography.cardTitle(size: 13)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.softBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(booking.returnInstructions, style: AppTypography.caption(size: 11.5)),
            ),
            if (booking.status == 'Pending' || booking.status == 'Confirmed') ...[
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    Navigator.of(ctx).pop();
                    await ref.read(rentalRepositoryProvider).cancelBooking(booking.id);
                    ref.invalidate(rentalBookingsProvider);
                  },
                  child: Text(
                    'Cancel booking',
                    style: AppTypography.cardTitle(size: 13).copyWith(color: AppColors.error),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repairsAsync = ref.watch(repairOrdersProvider);
    final rentalsAsync = ref.watch(rentalBookingsProvider);
    final query = _searchCtrl.text.trim().toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primaryText,
          onRefresh: () async {
            ref.invalidate(repairOrdersProvider);
            ref.invalidate(rentalBookingsProvider);
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('My orders', style: AppTypography.pageTitle(size: 24)),
                    IconButton(
                      icon: const Icon(Icons.search_rounded, color: AppColors.primaryText),
                      onPressed: () => setState(() => _showSearch = !_showSearch),
                    ),
                  ],
                ),
                if (_showSearch) ...[
                  const SizedBox(height: 8),
                  SsSearchField(
                    controller: _searchCtrl,
                    hintText: 'Search by order # or garment',
                    onChanged: (_) => setState(() {}),
                  ),
                ],
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _tabs.map((t) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 7),
                        child: SsFilterChip(
                          label: t,
                          selected: _tab == t,
                          onTap: () => setState(() => _tab = t),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: repairsAsync.when(
                    data: (repairs) => rentalsAsync.when(
                      data: (rentals) {
                        final entries = <_UnifiedOrder>[];

                        if (_tab != 'Rentals') {
                          for (final r in repairs) {
                            if (_tab == 'Active' && !r.isActive) continue;
                            if (_tab == 'Completed' && !r.isCompleted) continue;
                            if (_tab == 'Cancelled' && !r.isCancelled) continue;
                            if (query.isNotEmpty &&
                                !r.garmentTitle.toLowerCase().contains(query) &&
                                !r.orderCode.toLowerCase().contains(query)) {
                              continue;
                            }
                            entries.add(
                              _UnifiedOrder(
                                title: 'Repair · ${r.garmentTitle}',
                                code: r.orderCode,
                                status: r.status,
                                amount: '৳${r.totalPrice}',
                                image: r.serviceImageUrl,
                                createdAt: r.createdAt,
                                onTap: () => context.push('/repairs/${r.id}'),
                              ),
                            );
                          }
                        }

                        if (_tab != 'Repairs') {
                          for (final b in rentals) {
                            if (_tab == 'Active' && !b.isActive) continue;
                            if (_tab == 'Completed' && !b.isCompleted) continue;
                            if (_tab == 'Cancelled' && !b.isCancelled) continue;
                            if (query.isNotEmpty &&
                                !b.productTitle.toLowerCase().contains(query) &&
                                !b.bookingCode.toLowerCase().contains(query)) {
                              continue;
                            }
                            entries.add(
                              _UnifiedOrder(
                                title: 'Rental · ${b.productTitle}',
                                code: b.bookingCode,
                                status: b.status,
                                amount: '৳${b.totalAmount}',
                                image: b.productImage,
                                createdAt: b.createdAt,
                                onTap: () => _showRentalDetailSheet(b),
                              ),
                            );
                          }
                        }

                        entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

                        if (entries.isEmpty) {
                          return SsEmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: 'No orders yet',
                            subtitle: 'Book a garment repair or reserve a look for your next occasion.',
                            actionLabel: 'Explore services',
                            onAction: () => context.go('/explore'),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.only(bottom: 24),
                          itemCount: entries.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (_, index) {
                            final item = entries[index];
                            return GestureDetector(
                              onTap: item.onTap,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.cardBackground,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  children: [
                                    SsImage(
                                      imagePath: item.image,
                                      width: 82,
                                      height: 88,
                                      borderRadius: 14,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: AppTypography.cardTitle(size: 13.5),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            'Order #${item.code}',
                                            style: AppTypography.caption(size: 10.5),
                                          ),
                                          const SizedBox(height: 7),
                                          SsPillBadge(label: item.status, fontSize: 10),
                                          const SizedBox(height: 7),
                                          Text(item.amount, style: AppTypography.cardTitle(size: 12.5)),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right_rounded,
                                        color: AppColors.secondaryText),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                      loading: () => const SsLoadingIndicator(),
                      error: (e, _) => SsErrorState(
                        message: e.toString(),
                        onRetry: () => ref.invalidate(rentalBookingsProvider),
                      ),
                    ),
                    loading: () => const SsLoadingIndicator(),
                    error: (e, _) => SsErrorState(
                      message: e.toString(),
                      onRetry: () => ref.invalidate(repairOrdersProvider),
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

class _UnifiedOrder {
  const _UnifiedOrder({
    required this.title,
    required this.code,
    required this.status,
    required this.amount,
    required this.image,
    required this.createdAt,
    required this.onTap,
  });

  final String title;
  final String code;
  final String status;
  final String amount;
  final String image;
  final DateTime createdAt;
  final VoidCallback onTap;
}
