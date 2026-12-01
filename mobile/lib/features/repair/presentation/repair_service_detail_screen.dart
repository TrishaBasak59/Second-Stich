import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/widgets/ss_buttons.dart';
import '../../../core/widgets/ss_cards.dart';
import '../../../core/widgets/ss_states.dart';
import '../../../shared/models/repair_models.dart';
import '../../wishlist/data/wishlist_repository.dart';
import '../data/repair_repository.dart';

final singleServiceProvider =
    FutureProvider.family<RepairServiceModel, String>((ref, id) async {
  return ref.watch(repairRepositoryProvider).getServiceById(id);
});

class RepairServiceDetailScreen extends ConsumerWidget {
  const RepairServiceDetailScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final serviceAsync = ref.watch(singleServiceProvider(serviceId));
    final wishlistAsync = ref.watch(wishlistProvider);
    final isSaved = wishlistAsync.valueOrNull
            ?.any((w) => w.repairService?.id == serviceId) ??
        false;

    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      body: SafeArea(
        child: serviceAsync.when(
          data: (service) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SsBackHeader(
                  title: 'Service details',
                  trailing: IconButton(
                    icon: Icon(
                      isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isSaved ? AppColors.error : AppColors.primaryText,
                    ),
                    onPressed: () async {
                      await ref.read(wishlistRepositoryProvider).toggleService(service.id);
                      ref.invalidate(wishlistProvider);
                    },
                  ),
                ),
                const SizedBox(height: 14),
                SsImage(
                  imagePath: service.imageUrl,
                  width: double.infinity,
                  height: 255,
                  borderRadius: 20,
                ),
                const SizedBox(height: 18),
                Text(service.title, style: AppTypography.editorialDisplay(size: 28)),
                const SizedBox(height: 8),
                Text(
                  service.description,
                  style: AppTypography.body(size: 13, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 18),
                Text('What’s included', style: AppTypography.sectionTitle(size: 16)),
                const SizedBox(height: 10),
                ...service.whatsIncluded.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_rounded, size: 17, color: AppColors.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(item, style: AppTypography.body(size: 13)),
                        ),
                      ],
                    ),
                  ),
                ),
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
                      Text('STARTING FROM', style: AppTypography.pill(size: 9.5, color: AppColors.secondaryText)),
                      const SizedBox(height: 4),
                      Text('৳${service.basePrice}', style: AppTypography.sectionTitle(size: 22)),
                      const SizedBox(height: 4),
                      Text(
                        'Estimated ${service.estimatedDays} days · Final quote after garment review.',
                        style: AppTypography.caption(size: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SsPrimaryButton(
                  label: 'Book this service',
                  onPressed: () => context.push('/repair/book?serviceId=${service.id}'),
                ),
              ],
            ),
          ),
          loading: () => const SsLoadingIndicator(),
          error: (err, _) => SsErrorState(
            message: err.toString(),
            onRetry: () => ref.invalidate(singleServiceProvider(serviceId)),
          ),
        ),
      ),
    );
  }
}
