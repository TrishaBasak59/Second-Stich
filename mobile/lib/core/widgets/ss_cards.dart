import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../app/config/app_config.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class SsImage extends StatelessWidget {
  const SsImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.borderRadius = 16,
    this.fit = BoxFit.cover,
  });

  final String imagePath;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final localAsset = AppConfig.localCatalogAssetFor(imagePath);

    Widget child;
    if (imagePath.startsWith('assets/')) {
      child = Image.asset(
        imagePath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    } else if (localAsset != null) {
      child = Image.asset(
        localAsset,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => CachedNetworkImage(
          imageUrl: AppConfig.resolveRemoteImageUrl(imagePath),
          width: width,
          height: height,
          fit: fit,
          placeholder: (_, _) => _fallback(),
          errorWidget: (_, _, _) => _fallback(),
        ),
      );
    } else if (imagePath.isEmpty) {
      child = _fallback();
    } else {
      child = CachedNetworkImage(
        imageUrl: AppConfig.resolveRemoteImageUrl(imagePath),
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, _) => _fallback(),
        errorWidget: (_, _, _) => _fallback(),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: child,
    );
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: AppColors.secondaryBackground,
      alignment: Alignment.center,
      child: const Icon(Icons.checkroom_outlined, color: AppColors.accent, size: 28),
    );
  }
}

class SsBackHeader extends StatelessWidget {
  const SsBackHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onBack ?? () => Navigator.of(context).maybePop(),
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.chevron_left_rounded, size: 26, color: AppColors.primaryText),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              title,
              style: AppTypography.sectionTitle(size: 18),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class SsRentalGridCard extends StatelessWidget {
  const SsRentalGridCard({
    super.key,
    required this.title,
    required this.priceLabel,
    required this.imagePath,
    required this.onTap,
    this.isSaved = false,
    this.onToggleSave,
  });

  final String title;
  final String priceLabel;
  final String imagePath;
  final VoidCallback onTap;
  final bool isSaved;
  final VoidCallback? onToggleSave;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: SsImage(imagePath: imagePath, borderRadius: 14),
                  ),
                  if (onToggleSave != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onToggleSave,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            size: 16,
                            color: isSaved ? AppColors.error : AppColors.primaryText,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: AppTypography.cardTitle(size: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              priceLabel,
              style: AppTypography.caption(size: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 5),
            Text(
              'View details →',
              style: AppTypography.caption(size: 10, color: AppColors.primaryText)
                  .copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
