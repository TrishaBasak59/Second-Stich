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
import '../../../shared/models/repair_models.dart';
import '../data/repair_repository.dart';

final singleRepairProvider =
    FutureProvider.family<RepairOrderModel, String>((ref, id) async {
  return ref.watch(repairRepositoryProvider).getRepairById(id);
});

class RepairTrackingScreen extends ConsumerStatefulWidget {
  const RepairTrackingScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<RepairTrackingScreen> createState() => _RepairTrackingScreenState();
}

class _RepairTrackingScreenState extends ConsumerState<RepairTrackingScreen> {
  static const _journeySteps = [
    (status: 'Pending', title: 'Request received', note: 'Your repair request is confirmed.'),
    (status: 'Accepted', title: 'Accepted by atelier', note: 'A specialist tailor is assigned.'),
    (status: 'Pickup Scheduled', title: 'Pickup scheduled', note: 'Courier pickup scheduled.'),
    (status: 'Picked Up', title: 'Pickup completed', note: 'Your garment reached our tailor.'),
    (status: 'In Progress', title: 'Repair in progress', note: 'Careful work is underway.'),
    (status: 'Quality Check', title: 'Quality check', note: 'Final inspection before return.'),
    (status: 'Ready for Return', title: 'On its way home', note: 'Dispatched to your address.'),
    (status: 'Completed', title: 'Completed', note: 'Delivered back to your wardrobe.'),
  ];

  Future<void> _showReviewDialog(RepairOrderModel order) async {
    int rating = 5;
    final ctrl = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Rate your repair', style: AppTypography.sectionTitle(size: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return IconButton(
                    icon: Icon(
                      i < rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppColors.primaryText,
                      size: 28,
                    ),
                    onPressed: () => setDialogState(() => rating = i + 1),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: ctrl,
                maxLines: 3,
                decoration: const InputDecoration(hintText: 'How did the repair turn out?'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('Cancel', style: AppTypography.caption()),
            ),
            TextButton(
              onPressed: () async {
                if (ctrl.text.trim().length < 3) return;
                await ref.read(repairRepositoryProvider).submitOrderReview(
                      repairOrderId: order.id,
                      rating: rating,
                      comment: ctrl.text.trim(),
                    );
                if (ctx.mounted) Navigator.of(ctx).pop(true);
              },
              child: Text('Submit', style: AppTypography.cardTitle()),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (submitted == true && mounted) {
      ref.invalidate(singleRepairProvider(widget.orderId));
      ref.invalidate(repairOrdersProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thank you for reviewing your repair!')),
      );
    }
  }

  Future<void> _confirmCancel(RepairOrderModel order) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Cancel repair order?', style: AppTypography.sectionTitle(size: 18)),
        content: Text(
          'Are you sure you want to cancel order #${order.orderCode}?',
          style: AppTypography.body(size: 13, color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Keep order', style: AppTypography.caption()),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Cancel order', style: AppTypography.cardTitle(size: 13).copyWith(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(repairRepositoryProvider).cancelRepair(order.id);
      ref.invalidate(singleRepairProvider(widget.orderId));
      ref.invalidate(repairOrdersProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderAsync = ref.watch(singleRepairProvider(widget.orderId));

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: orderAsync.when(
          data: (order) {
            final currentStepIndex =
                _journeySteps.indexWhere((s) => s.status == order.status);

            return RefreshIndicator(
              color: AppColors.primaryText,
              onRefresh: () async => ref.invalidate(singleRepairProvider(widget.orderId)),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SsBackHeader(
                      title: 'Track your repair',
                      trailing: ['Pending', 'Accepted', 'Pickup Scheduled'].contains(order.status)
                          ? PopupMenuButton<String>(
                              icon: const Icon(Icons.more_horiz_rounded, color: AppColors.primaryText),
                              color: AppColors.cardBackground,
                              onSelected: (v) {
                                if (v == 'cancel') _confirmCancel(order);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'cancel', child: Text('Cancel order')),
                              ],
                            )
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SsPillBadge(
                            label: order.status.toUpperCase(),
                            backgroundColor: order.isCancelled
                                ? AppColors.error.withValues(alpha: 0.12)
                                : AppColors.border,
                            textColor: order.isCancelled ? AppColors.error : AppColors.primaryText,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            order.isCancelled
                                ? 'This order has been cancelled.'
                                : order.isCompleted
                                    ? 'Your garment is ready to wear.'
                                    : 'Your garment is in good hands.',
                            style: AppTypography.sectionTitle(size: 19),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Order #${order.orderCode}  ·  ${order.garmentTitle}',
                            style: AppTypography.caption(size: 11.5),
                          ),
                          const SizedBox(height: 12),
                          SsImage(
                            imagePath: order.serviceImageUrl.isNotEmpty
                                ? order.serviceImageUrl
                                : 'assets/images/repair_atelier.jpg',
                            width: double.infinity,
                            height: 124,
                            borderRadius: 14,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text('Repair journey', style: AppTypography.sectionTitle(size: 17)),
                    const SizedBox(height: 10),

                    if (order.isCancelled)
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.softBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Cancelled on ${DateFormat.yMMMd().format(order.updatedAt)}',
                          style: AppTypography.body(size: 13),
                        ),
                      )
                    else
                      Column(
                        children: List.generate(_journeySteps.length, (index) {
                          final step = _journeySteps[index];
                          final done = currentStepIndex > index || order.isCompleted;
                          final active = currentStepIndex == index && !order.isCompleted;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: done
                                        ? AppColors.primaryText
                                        : active
                                            ? AppColors.accent
                                            : AppColors.secondaryBackground,
                                  ),
                                  child: done
                                      ? const Icon(Icons.check, size: 13, color: Colors.white)
                                      : active
                                          ? Center(
                                              child: Container(
                                                width: 8,
                                                height: 8,
                                                decoration: const BoxDecoration(
                                                  color: Colors.white,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            )
                                          : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        step.title,
                                        style: AppTypography.cardTitle(size: 13.5).copyWith(
                                          color: (done || active)
                                              ? AppColors.primaryText
                                              : AppColors.secondaryText,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(step.note, style: AppTypography.caption(size: 11)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    const SizedBox(height: 16),

                    // Order breakdown card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Order details', style: AppTypography.cardTitle(size: 14)),
                          const SizedBox(height: 8),
                          _detailRow('Service', order.serviceTitle),
                          _detailRow('Category', order.garmentCategory),
                          _detailRow('Pickup', '${DateFormat.MMMd().format(order.pickupDate)} · ${order.pickupTimeSlot}'),
                          _detailRow('Address', order.pickupAddressSummary),
                          _detailRow('Total (Cash on Pickup)', '৳${order.totalPrice}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    GestureDetector(
                      onTap: () => context.push('/support?orderRef=${order.orderCode}'),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.softBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Need help with your order?', style: AppTypography.cardTitle(size: 12.5)),
                            Text('Contact us →', style: AppTypography.cardTitle(size: 11.5)),
                          ],
                        ),
                      ),
                    ),
                    if (order.isCompleted && !order.reviewSubmitted) ...[
                      const SizedBox(height: 16),
                      SsPrimaryButton(
                        label: 'Leave a rating & review',
                        onPressed: () => _showReviewDialog(order),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
          loading: () => const SsLoadingIndicator(),
          error: (err, _) => SsErrorState(
            message: err.toString(),
            onRetry: () => ref.invalidate(singleRepairProvider(widget.orderId)),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 110, child: Text(label, style: AppTypography.caption(size: 11.5))),
          Expanded(child: Text(value, style: AppTypography.body(size: 12.5))),
        ],
      ),
    );
  }
}
