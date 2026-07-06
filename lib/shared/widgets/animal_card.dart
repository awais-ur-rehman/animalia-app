import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/models/animal.dart';
import 'shimmer_box.dart';

class AnimalCard extends StatelessWidget {
  final Animal animal;
  final bool locked;
  final VoidCallback? onTap;

  const AnimalCard({
    super.key,
    required this.animal,
    required this.locked,
    this.onTap,
  });

  static const _greyMatrix = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: locked ? null : onTap,
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        clipBehavior: Clip.hardEdge,
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      animal.category.toUpperCase(),
                      style: AppTextStyles.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '— ${animal.name}',
                      style: AppTextStyles.title.copyWith(
                        fontSize: 18,
                        color: locked ? AppColors.secondary : AppColors.primary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (locked) ...[
                      const SizedBox(height: 6),
                      const Icon(Icons.lock_outline, size: 14, color: AppColors.secondary),
                    ],
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 120,
              child: animal.imageUrl != null
                  ? ColorFiltered(
                      colorFilter: _greyMatrix,
                      child: Opacity(
                        opacity: locked ? 0.4 : 1.0,
                        child: CachedNetworkImage(
                          imageUrl: animal.imageUrl!,
                          fit: BoxFit.cover,
                          height: 110,
                          placeholder: (context, url) => const ShimmerBox(height: 110),
                          errorWidget: (context, url, err) => const ColoredBox(color: AppColors.background),
                        ),
                      ),
                    )
                  : const ShimmerBox(height: 110),
            ),
          ],
        ),
      ),
    );
  }
}
