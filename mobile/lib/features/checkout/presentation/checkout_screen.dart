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
import '../../../shared/models/address_model.dart';
import '../../../shared/models/rental_models.dart';
import '../../../shared/models/repair_models.dart';
import '../../profile/data/profile_repository.dart';
import '../../rental/data/rental_repository.dart';
import '../../repair/data/repair_repository.dart';

class CheckoutPayload {
  CheckoutPayload.repair({
    required this.service,
    required this.garmentCategory,
    required this.garmentTitle,
    required this.issueDescription,
    required this.garmentPhotos,
  })  : isRepair = true,
        product = null,
        size = null,
        startDate = null,
        endDate = null,
        availability = null;

  CheckoutPayload.rental({
    required this.product,
    required this.size,
    required this.startDate,
    required this.endDate,
    required this.availability,
  })  : isRepair = false,
        service = null,
        garmentCategory = null,
        garmentTitle = null,
        issueDescription = null,
        garmentPhotos = const [];

  final bool isRepair;
  final RepairServiceModel? service;
  final String? garmentCategory;
  final String? garmentTitle;
  final String? issueDescription;
  final List<String> garmentPhotos;

  final RentalProductModel? product;
  final String? size;
  final DateTime? startDate;
  final DateTime? endDate;
  final RentalAvailabilityResult? availability;
}

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key, required this.payload});

  final CheckoutPayload payload;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String? _selectedAddressId;
  int _scheduleChoice = 1; // 0: Today, 1: Tomorrow, 2: Custom
  DateTime _pickupDate = DateTime.now().add(const Duration(days: 1));
  String _timeSlot = '10:00 AM - 1:00 PM';
  bool _submitting = false;

  static const _timeSlots = [
    '10:00 AM - 1:00 PM',
    '2:00 PM - 5:00 PM',
    '5:00 PM - 8:00 PM',
  ];

  Future<void> _pickCustomDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _pickupDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() {
        _scheduleChoice = 2;
        _pickupDate = picked;
      });
    }
  }

  Future<void> _confirmBooking(List<AddressModel> addresses) async {
    final addressId = _selectedAddressId ?? (addresses.isNotEmpty ? addresses.first.id : null);
    if (addressId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a pickup/delivery address first')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      String code;
      String route;
      if (widget.payload.isRepair) {
        final order = await ref.read(repairRepositoryProvider).createRepairOrder(
              serviceId: widget.payload.service!.id,
              garmentCategory: widget.payload.garmentCategory!,
              garmentTitle: widget.payload.garmentTitle!,
              issueDescription: widget.payload.issueDescription!,
              garmentPhotos: widget.payload.garmentPhotos,
              addressId: addressId,
              pickupDate: _pickupDate,
              pickupTimeSlot: _timeSlot,
            );
        ref.invalidate(repairOrdersProvider);
        code = order.orderCode;
        route = '/repairs/${order.id}';
      } else {
        final booking = await ref.read(rentalRepositoryProvider).createBooking(
              productId: widget.payload.product!.id,
              size: widget.payload.size!,
              startDate: widget.payload.startDate!,
              endDate: widget.payload.endDate!,
              addressId: addressId,
            );
        ref.invalidate(rentalBookingsProvider);
        code = booking.bookingCode;
        route = '/orders';
      }

      ref.invalidate(notificationsProvider);
      if (!mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.cardBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          title: Text('Booking confirmed', style: AppTypography.editorialDisplay(size: 26)),
          content: Text(
            'Your SecondStitch reference is #$code. We have sent a confirmation to your notifications.',
            style: AppTypography.body(size: 13, color: AppColors.secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                context.go(route);
              },
              child: Text('View booking', style: AppTypography.cardTitle(size: 13.5)),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final addressesAsync = ref.watch(addressesProvider);
    final isRepair = widget.payload.isRepair;

    final baseAmount = isRepair
        ? widget.payload.service!.basePrice
        : widget.payload.availability!.rentalSubtotal;
    final deliveryFee = isRepair ? 80 : widget.payload.availability!.deliveryFee;
    final total = baseAmount + deliveryFee;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: addressesAsync.when(
          data: (addresses) {
            final selectedAddr = addresses.isEmpty
                ? null
                : addresses.firstWhere(
                    (a) => a.id == _selectedAddressId,
                    orElse: () => addresses.firstWhere(
                      (a) => a.isDefault,
                      orElse: () => addresses.first,
                    ),
                  );
            if (_selectedAddressId == null && selectedAddr != null) {
              _selectedAddressId = selectedAddr.id;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SsBackHeader(title: 'Booking summary'),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text('01  Details', style: AppTypography.caption(size: 11, color: AppColors.primaryText).copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 10),
                      Text('02  Schedule', style: AppTypography.caption(size: 11)),
                      const SizedBox(width: 10),
                      Text('03  Confirm', style: AppTypography.caption(size: 11)),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Selected Item Summary
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        SsImage(
                          imagePath: isRepair
                              ? widget.payload.service!.imageUrl
                              : widget.payload.product!.primaryImage,
                          width: 60,
                          height: 60,
                          borderRadius: 12,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isRepair
                                    ? '${widget.payload.service!.title} · ${widget.payload.garmentTitle}'
                                    : widget.payload.product!.title,
                                style: AppTypography.cardTitle(size: 14),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                isRepair
                                    ? 'Category: ${widget.payload.garmentCategory}'
                                    : 'Size ${widget.payload.size} · ${DateFormat.MMMd().format(widget.payload.startDate!)} – ${DateFormat.MMMd().format(widget.payload.endDate!)}',
                                style: AppTypography.caption(size: 11.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Address Section matching Figma 13
                  Text(isRepair ? 'Pickup address' : 'Delivery address',
                      style: AppTypography.sectionTitle(size: 16)),
                  const SizedBox(height: 10),
                  if (selectedAddr == null)
                    SsSecondaryButton(
                      label: '+ Add pickup / delivery address',
                      onPressed: () async {
                        await context.push('/profile/addresses');
                        ref.invalidate(addressesProvider);
                      },
                    )
                  else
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
                          Row(
                            children: [
                              Text(selectedAddr.label, style: AppTypography.cardTitle(size: 13.5)),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: () async {
                                  if (addresses.length > 1) {
                                    final nextId = await showModalBottomSheet<String>(
                                      context: context,
                                      backgroundColor: AppColors.cardBackground,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                                      ),
                                      builder: (ctx) => Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text('Choose address', style: AppTypography.sectionTitle(size: 17)),
                                            const SizedBox(height: 12),
                                            ...addresses.map(
                                              (a) => ListTile(
                                                contentPadding: EdgeInsets.zero,
                                                title: Text(a.label, style: AppTypography.cardTitle()),
                                                subtitle: Text(a.summaryLine, style: AppTypography.caption()),
                                                trailing: a.id == selectedAddr.id
                                                    ? const Icon(Icons.check, color: AppColors.primaryText)
                                                    : null,
                                                onTap: () => Navigator.of(ctx).pop(a.id),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                    if (nextId != null) setState(() => _selectedAddressId = nextId);
                                  } else {
                                    await context.push('/profile/addresses');
                                    ref.invalidate(addressesProvider);
                                  }
                                },
                                child: Text(
                                  'CHANGE',
                                  style: AppTypography.pill(size: 10, color: AppColors.primaryText),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(selectedAddr.summaryLine, style: AppTypography.caption(size: 12)),
                        ],
                      ),
                    ),

                  if (isRepair) ...[
                    const SizedBox(height: 18),
                    Text('Pickup schedule', style: AppTypography.sectionTitle(size: 16)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SsFilterChip(
                          label: 'Today',
                          selected: _scheduleChoice == 0,
                          onTap: () => setState(() {
                            _scheduleChoice = 0;
                            _pickupDate = DateTime.now();
                          }),
                        ),
                        const SizedBox(width: 8),
                        SsFilterChip(
                          label: 'Tomorrow',
                          selected: _scheduleChoice == 1,
                          onTap: () => setState(() {
                            _scheduleChoice = 1;
                            _pickupDate = DateTime.now().add(const Duration(days: 1));
                          }),
                        ),
                        const SizedBox(width: 8),
                        SsFilterChip(
                          label: _scheduleChoice == 2
                              ? DateFormat.MMMd().format(_pickupDate)
                              : 'Choose date',
                          selected: _scheduleChoice == 2,
                          onTap: _pickCustomDate,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _timeSlots.map((slot) {
                        return SsFilterChip(
                          label: slot,
                          selected: _timeSlot == slot,
                          unselectedColor: AppColors.cardBackground,
                          onTap: () => setState(() => _timeSlot = slot),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 18),
                  Text('Payment method', style: AppTypography.sectionTitle(size: 16)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.primaryText, width: 1.3),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.payments_outlined, color: AppColors.primaryText, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isRepair ? 'Cash on Pickup' : 'Cash on Delivery',
                                style: AppTypography.cardTitle(size: 13.5),
                              ),
                              Text(
                                'Pay upon courier arrival in Dhaka',
                                style: AppTypography.caption(size: 11),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.check_circle_rounded, color: AppColors.primaryText, size: 19),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.softBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.credit_card_outlined, color: AppColors.secondaryText, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Online Payment (bKash / Cards) — Coming soon',
                            style: AppTypography.caption(size: 11.5),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),
                  Text('Order summary', style: AppTypography.sectionTitle(size: 16)),
                  const SizedBox(height: 10),
                  _priceRow(isRepair ? 'Repair service' : 'Rental subtotal', '৳$baseAmount'),
                  const SizedBox(height: 8),
                  _priceRow(isRepair ? 'Pickup & return' : 'Delivery & return', '৳$deliveryFee'),
                  if (!isRepair && widget.payload.availability!.securityDeposit > 0) ...[
                    const SizedBox(height: 8),
                    _priceRow(
                      'Refundable deposit (held on delivery)',
                      '৳${widget.payload.availability!.securityDeposit}',
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(color: AppColors.border),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total', style: AppTypography.cardTitle(size: 15)),
                      Text(
                        '৳$total',
                        style: AppTypography.sectionTitle(size: 18).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SsPrimaryButton(
                    label: 'Confirm booking',
                    isLoading: _submitting,
                    onPressed: () => _confirmBooking(addresses),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You can review the details before final confirmation.',
                    style: AppTypography.caption(size: 10.5),
                  ),
                ],
              ),
            );
          },
          loading: () => const SsLoadingIndicator(),
          error: (err, _) => SsErrorState(
            message: err.toString(),
            onRetry: () => ref.invalidate(addressesProvider),
          ),
        ),
      ),
    );
  }

  Widget _priceRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.caption(size: 12.5)),
        Text(amount, style: AppTypography.cardTitle(size: 13)),
      ],
    );
  }
}
