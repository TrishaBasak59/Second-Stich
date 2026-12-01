import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_inputs.dart';
import '../../../core/widgets/ss_states.dart';
import '../data/repair_repository.dart';

class RepairServicesScreen extends ConsumerStatefulWidget {
  const RepairServicesScreen({super.key});

  @override
  ConsumerState<RepairServicesScreen> createState() => _RepairServicesScreenState();
}

class _RepairServicesScreenState extends ConsumerState<RepairServicesScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(repairServicesProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SsBackHeader(title: 'Clothing repair'),
              const SizedBox(height: 12),
              Text(
                'Keep your favourites\nin rotation.',
                style: AppTypography.editorialDisplay(size: 30),
              ),
              const SizedBox(height: 6),
              Text(
                'Expert care for the pieces you love.',
                style: AppTypography.caption(size: 12.5),
              ),
              const SizedBox(height: 14),
              SsSearchField(
                controller: _searchCtrl,
                hintText: 'Find a repair service',
                onChanged: (val) {
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 280), () {
                    if (mounted) setState(() => _query = val.trim());
                  });
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: servicesAsync.when(
                  data: (services) {
                    if (services.isEmpty) {
                      return const SsEmptyState(
                        icon: Icons.content_cut_rounded,
                        title: 'No repair services found',
                        subtitle: 'Try searching for alterations, hemming, zip, or refresh.',
                      );
                    }
                    return ListView.separated(
                      itemCount: services.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final service = services[index];
                        return GestureDetector(
                          onTap: () => context.push('/repair/services/${service.id}'),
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
                                  imagePath: service.imageUrl,
                                  width: 76,
                                  height: 72,
                                  borderRadius: 14,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(service.title, style: AppTypography.cardTitle(size: 14)),
                                      const SizedBox(height: 4),
                                      Text(
                                        'From ৳${service.basePrice}',
                                        style: AppTypography.caption(size: 11.5),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'View service →',
                                        style: AppTypography.caption(
                                          size: 10.5,
                                          color: AppColors.primaryText,
                                        ).copyWith(fontWeight: FontWeight.w500),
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
                        );
                      },
                    );
                  },
                  loading: () => const SsLoadingIndicator(),
                  error: (err, _) => SsErrorState(
                    message: err.toString(),
                    onRetry: () => ref.invalidate(repairServicesProvider(_query)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
