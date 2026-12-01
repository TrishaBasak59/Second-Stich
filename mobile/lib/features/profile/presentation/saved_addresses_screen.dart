import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_chips.dart';
import '../../../core/widgets/ss_inputs.dart';
import '../../../core/widgets/ss_states.dart';
import '../../../shared/models/address_model.dart';
import '../../authentication/presentation/auth_controller.dart';
import '../data/profile_repository.dart';

class SavedAddressesScreen extends ConsumerWidget {
  const SavedAddressesScreen({super.key});

  Future<void> _openAddressDialog(
    BuildContext context,
    WidgetRef ref, {
    AddressModel? existing,
  }) async {
    final user = ref.read(authControllerProvider).user;
    final labelCtrl = TextEditingController(text: existing?.label ?? 'Home');
    final nameCtrl =
        TextEditingController(text: existing?.recipientName ?? user?.fullName ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? user?.phone ?? '');
    final streetCtrl = TextEditingController(text: existing?.street ?? '');
    final areaCtrl = TextEditingController(text: existing?.area ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? 'Dhaka');
    bool isDefault = existing?.isDefault ?? true;
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.primaryBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null ? 'Add new address' : 'Edit address',
                    style: AppTypography.sectionTitle(size: 18),
                  ),
                  const SizedBox(height: 14),
                  SsTextField(
                    label: 'Label (e.g. Home, Work)',
                    controller: labelCtrl,
                    validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  SsTextField(
                    label: 'Recipient name',
                    controller: nameCtrl,
                    validator: (v) => v == null || v.trim().length < 2 ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  SsTextField(
                    label: 'Phone number',
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    validator: (v) => v == null || v.trim().length < 7 ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  SsTextField(
                    label: 'House / Street',
                    controller: streetCtrl,
                    validator: (v) => v == null || v.trim().length < 3 ? 'Required' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SsTextField(
                          label: 'Area',
                          controller: areaCtrl,
                          validator: (v) => v == null || v.trim().length < 2 ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SsTextField(
                          label: 'City',
                          controller: cityCtrl,
                          validator: (v) => v == null || v.trim().length < 2 ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  CheckboxListTile(
                    value: isDefault,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.primaryText,
                    title: Text('Set as default address', style: AppTypography.body(size: 13)),
                    onChanged: (v) => setModalState(() => isDefault = v ?? false),
                  ),
                  const SizedBox(height: 12),
                  SsPrimaryButton(
                    label: 'Save address',
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;
                      await ref.read(profileRepositoryProvider).saveAddress(
                            id: existing?.id,
                            label: labelCtrl.text.trim(),
                            recipientName: nameCtrl.text.trim(),
                            phone: phoneCtrl.text.trim(),
                            street: streetCtrl.text.trim(),
                            area: areaCtrl.text.trim(),
                            city: cityCtrl.text.trim(),
                            isDefault: isDefault,
                          );
                      if (ctx.mounted) Navigator.of(ctx).pop(true);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    labelCtrl.dispose();
    nameCtrl.dispose();
    phoneCtrl.dispose();
    streetCtrl.dispose();
    areaCtrl.dispose();
    cityCtrl.dispose();

    if (saved == true) {
      ref.invalidate(addressesProvider);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressesAsync = ref.watch(addressesProvider);

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SsBackHeader(title: 'Saved addresses'),
              const SizedBox(height: 8),
              Text(
                'Where should we collect and return your garments?',
                style: AppTypography.caption(size: 12.5),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: addressesAsync.when(
                  data: (addresses) {
                    if (addresses.isEmpty) {
                      return SsEmptyState(
                        icon: Icons.location_on_outlined,
                        title: 'No saved addresses yet',
                        subtitle: 'Add your Dhaka pickup and delivery address to book repairs or rentals.',
                        actionLabel: '+ Add address',
                        onAction: () => _openAddressDialog(context, ref),
                      );
                    }
                    return ListView.separated(
                      itemCount: addresses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, index) {
                        final addr = addresses[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: addr.isDefault ? AppColors.primaryText : AppColors.border,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(addr.label, style: AppTypography.cardTitle(size: 14)),
                                  const SizedBox(width: 10),
                                  if (addr.isDefault)
                                    const SsPillBadge(label: 'DEFAULT', fontSize: 9.5)
                                  else
                                    GestureDetector(
                                      onTap: () async {
                                        await ref
                                            .read(profileRepositoryProvider)
                                            .setDefaultAddress(addr.id);
                                        ref.invalidate(addressesProvider);
                                      },
                                      child: const SsPillBadge(label: 'SET DEFAULT', fontSize: 9.5),
                                    ),
                                  const Spacer(),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded,
                                        size: 18, color: AppColors.secondaryText),
                                    onPressed: () async {
                                      await ref
                                          .read(profileRepositoryProvider)
                                          .deleteAddress(addr.id);
                                      ref.invalidate(addressesProvider);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(addr.summaryLine, style: AppTypography.caption(size: 12)),
                              const SizedBox(height: 8),
                              GestureDetector(
                                onTap: () => _openAddressDialog(context, ref, existing: addr),
                                child: Text(
                                  'Edit address →',
                                  style: AppTypography.caption(
                                    size: 11,
                                    color: AppColors.primaryText,
                                  ).copyWith(fontWeight: FontWeight.w500),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  loading: () => const SsLoadingIndicator(),
                  error: (err, _) => SsErrorState(
                    message: err.toString(),
                    onRetry: () => ref.invalidate(addressesProvider),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SsSecondaryButton(
                label: '+ Add new address',
                onPressed: () => _openAddressDialog(context, ref),
              ),
              const SizedBox(height: 10),
              SsPrimaryButton(
                label: 'Done',
                onPressed: () => context.pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
