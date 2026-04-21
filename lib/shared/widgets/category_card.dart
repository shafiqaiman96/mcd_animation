import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../models/category_model.dart';

class CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;
  final bool isCompact;
  final bool isSelected;
  final Color? unselectedColor;
  final double imageHeight;
  final double iconSize;
  final double labelFontSize;

  const CategoryCard({
    super.key,
    required this.category,
    required this.onTap,
    this.isCompact = false,
    this.isSelected = false,
    this.unselectedColor,
    this.imageHeight = 40,
    this.iconSize = 32,
    this.labelFontSize = 11,
  });

  @override
  Widget build(BuildContext context) {
    if (isCompact) {
      return _CompactCard(
        category: category,
        onTap: onTap,
        isSelected: isSelected,
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.mcdonaldsYellow
              : (unselectedColor ?? category.color),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.10 : 0.05),
              blurRadius: isSelected ? 14 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    category.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: CachedNetworkImage(
                              imageUrl: category.imageUrl!,
                              height: imageHeight,
                              fit: BoxFit.contain,
                              placeholder: (_, _) => Icon(
                                category.icon,
                                size: iconSize,
                                color: AppColors.textBlack,
                              ),
                              errorWidget: (_, _, _) => Icon(
                                category.icon,
                                size: iconSize,
                                color: AppColors.textBlack,
                              ),
                            ),
                          )
                        : Icon(
                            category.icon,
                            size: iconSize,
                            color: AppColors.textBlack,
                          ),
                    const SizedBox(height: 8),
                    Text(
                      category.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.textBlack,
                        fontSize: labelFontSize,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            if (category.badge != null)
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      category.badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CompactCard extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;
  final bool isSelected;

  const _CompactCard({
    required this.category,
    required this.onTap,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = isSelected ? Colors.white : AppColors.textBlack;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.textBlack : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isSelected ? 0.15 : 0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            category.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: category.imageUrl!,
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                    placeholder: (_, _) =>
                        Icon(category.icon, size: 20, color: iconColor),
                    errorWidget: (_, _, _) =>
                        Icon(category.icon, size: 20, color: iconColor),
                  )
                : Icon(category.icon, size: 20, color: iconColor),
            const SizedBox(width: 6),
            Text(
              category.name.replaceAll('\n', ' '),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textBlack,
              ),
            ),
            if (category.badge != null) ...[
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  category.badge!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}