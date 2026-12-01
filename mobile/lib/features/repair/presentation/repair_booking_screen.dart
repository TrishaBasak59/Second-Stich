import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_chips.dart';
import '../../../core/widgets/ss_inputs.dart';
import '../../../core/widgets/ss_states.dart';
import '../../../shared/models/repair_models.dart';
import '../../checkout/presentation/checkout_screen.dart';
import '../data/repair_repository.dart';

class RepairBookingScreen extends ConsumerStatefulWidget {
  const RepairBookingScreen({super.key, this.preselectedServiceId});

  final String? preselectedServiceId;

  @override
  ConsumerState<RepairBookingScreen> createState() => _RepairBookingScreenState();
}

class _RepairBookingScreenState extends ConsumerState<RepairBookingScreen> {
  int _step = 0; // 0: Garment & Service, 1: Photos & Details
  String _selectedGarment = 'Tops';
  RepairServiceModel? _selectedService;

  final _garmentTitleCtrl = TextEditingController();
  final _issueCtrl = TextEditingController();
  final _picker = ImagePicker();
  final List<XFile> _pickedPhotos = [];
  bool _uploading = false;

  static const _garments = [
    (name: 'Tops', image: 'assets/images/rental_linen_shirt.jpg'),
    (name: 'Trousers', image: 'assets/images/rental_occasion_suit.jpg'),
    (name: 'Dresses', image: 'assets/images/rental_satin_dress.jpg'),
  ];

  @override
  void dispose() {
    _garmentTitleCtrl.dispose();
    _issueCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_pickedPhotos.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maximum 4 photos per repair booking')),
      );
      return;
    }
    try {
      final file = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 82);
      if (file != null && mounted) {
        setState(() => _pickedPhotos.add(file));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not pick image: $e')),
        );
      }
    }
  }

  Future<void> _continueToCheckout() async {
    if (_selectedService == null) return;
    if (_garmentTitleCtrl.text.trim().length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your garment name (e.g. Linen shirt)')),
      );
      return;
    }
    if (_issueCtrl.text.trim().length < 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please describe the repair needed')),
      );
      return;
    }

    setState(() => _uploading = true);
    try {
      final uploadedUrls = _pickedPhotos.isEmpty
          ? <String>[]
          : await ref.read(repairRepositoryProvider).uploadGarmentPhotos(_pickedPhotos);

      if (!mounted) return;
      context.push(
        '/checkout',
        extra: CheckoutPayload.repair(
          service: _selectedService!,
          garmentCategory: _selectedGarment,
          garmentTitle: _garmentTitleCtrl.text.trim(),
          issueDescription: _issueCtrl.text.trim(),
          garmentPhotos: uploadedUrls,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(repairServicesProvider(''));

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: servicesAsync.when(
          data: (services) {
            if (_selectedService == null && services.isNotEmpty) {
              _selectedService = services.firstWhere(
                (s) => s.id == widget.preselectedServiceId,
                orElse: () => services.first,
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SsBackHeader(
                    title: 'Book a repair',
                    onBack: () {
                      if (_step == 1) {
                        setState(() => _step = 0);
                      } else {
                        context.pop();
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Let’s make it feel\nnew again.',
                    style: AppTypography.editorialDisplay(size: 30),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tell us a little about the piece you’d like to repair.',
                    style: AppTypography.caption(size: 12.5),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      SsFilterChip(
                        label: '1  Garment',
                        selected: _step == 0,
                        onTap: () => setState(() => _step = 0),
                      ),
                      const SizedBox(width: 8),
                      SsFilterChip(
                        label: '2  Details',
                        selected: _step == 1,
                        onTap: () => setState(() => _step = 1),
                      ),
                      const SizedBox(width: 8),
                      const SsPillBadge(label: '3  Pickup'),
                    ],
                  ),
                  const SizedBox(height: 20),

                  if (_step == 0) ...[
                    Text('Choose garment type', style: AppTypography.sectionTitle(size: 16)),
                    const SizedBox(height: 12),
                    Row(
                      children: _garments.map((g) {
                        final selected = _selectedGarment == g.name;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedGarment = g.name),
                            child: Container(
                              margin: EdgeInsets.only(
                                right: g.name == _garments.last.name ? 0 : 9,
                              ),
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: selected ? AppColors.primaryText : AppColors.border,
                                  width: selected ? 1.5 : 1,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SsImage(
                                    imagePath: g.image,
                                    width: double.infinity,
                                    height: 76,
                                    borderRadius: 13,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(g.name, style: AppTypography.cardTitle(size: 12.5)),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    Text('What needs attention?', style: AppTypography.sectionTitle(size: 16)),
                    const SizedBox(height: 12),
                    ...services.map((service) {
                      final selected = _selectedService?.id == service.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedService = service),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected ? AppColors.primaryText : AppColors.border,
                                width: selected ? 1.4 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(service.title, style: AppTypography.body(size: 13.5)),
                                      Text(
                                        'From ৳${service.basePrice} · ${service.estimatedDays} days',
                                        style: AppTypography.caption(size: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  selected ? Icons.check_circle_rounded : Icons.add_rounded,
                                  color: selected ? AppColors.primaryText : AppColors.secondaryText,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.softBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ESTIMATED STARTING PRICE',
                            style: AppTypography.pill(size: 9.5, color: AppColors.secondaryText),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'From ৳${_selectedService?.basePrice ?? 250}',
                            style: AppTypography.sectionTitle(size: 22),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Final quote confirmed after tailor review.',
                            style: AppTypography.caption(size: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SsPrimaryButton(
                      label: 'Continue to details',
                      onPressed: _selectedService == null ? null : () => setState(() => _step = 1),
                    ),
                  ] else ...[
                    SsTextField(
                      label: 'Garment name',
                      controller: _garmentTitleCtrl,
                      hintText: 'e.g. Cream linen shirt',
                    ),
                    const SizedBox(height: 14),
                    SsTextField(
                      label: 'Describe the repair problem',
                      controller: _issueCtrl,
                      hintText: 'Tell our tailor where the tear, zip, or fit adjustment is needed...',
                      maxLines: 4,
                    ),
                    const SizedBox(height: 16),
                    Text('Garment photos (optional)', style: AppTypography.sectionTitle(size: 15)),
                    const SizedBox(height: 6),
                    Text(
                      'Clear photos help our tailor prepare an accurate quote.',
                      style: AppTypography.caption(size: 11.5),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ..._pickedPhotos.asMap().entries.map((entry) {
                          return Stack(
                            children: [
                              FutureBuilder<Uint8List>(
                                future: entry.value.readAsBytes(),
                                builder: (_, snap) {
                                  if (!snap.hasData) {
                                    return Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: AppColors.softBackground,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    );
                                  }
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.memory(
                                      snap.data!,
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                    ),
                                  );
                                },
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => setState(() => _pickedPhotos.removeAt(entry.key)),
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryText,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.close, size: 12, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                        GestureDetector(
                          onTap: () => _pickPhoto(ImageSource.gallery),
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add_photo_alternate_outlined,
                                    size: 22, color: AppColors.primaryText),
                                const SizedBox(height: 4),
                                Text('Gallery', style: AppTypography.caption(size: 10)),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _pickPhoto(ImageSource.camera),
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.cardBackground,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.photo_camera_outlined,
                                    size: 22, color: AppColors.primaryText),
                                const SizedBox(height: 4),
                                Text('Camera', style: AppTypography.caption(size: 10)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SsPrimaryButton(
                      label: 'Continue to pickup & summary',
                      isLoading: _uploading,
                      onPressed: _continueToCheckout,
                    ),
                  ],
                ],
              ),
            );
          },
          loading: () => const SsLoadingIndicator(),
          error: (err, _) => SsErrorState(
            message: err.toString(),
            onRetry: () => ref.invalidate(repairServicesProvider('')),
          ),
        ),
      ),
    );
  }
}
