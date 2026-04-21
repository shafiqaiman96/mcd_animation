import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../models/order_item_model.dart';
import 'order_summary_card.dart';
import 'staggered_animation_wrapper.dart';

class OrderSidebar extends StatelessWidget {
  final List<OrderItemModel> items;
  final void Function(OrderItemModel item, int delta)? onQuantityChanged;
  final Widget? bottomSection;
  final bool animateBottomSection;
  final int bottomAnimationIndex;

  const OrderSidebar({
    super.key,
    required this.items,
    this.onQuantityChanged,
    this.bottomSection,
    this.animateBottomSection = false,
    this.bottomAnimationIndex = 2,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = bottomSection;
    final bottomChild = bottom == null
        ? const SizedBox.shrink()
        : animateBottomSection
        ? StaggeredAnimationWrapper(index: bottomAnimationIndex, child: bottom)
        : bottom;

    return Container(
      color: const Color(0xFFFAFAFA),
      padding: const EdgeInsets.only(top: 16, left: 16, right: 16, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(Icons.flag, color: Colors.black54, size: 20),
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'My\nOrder',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.1,
              color: AppColors.textBlack,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Take Out',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),
          const Divider(color: Color(0xFFEEEEEE)),
          const SizedBox(height: 16),
          Expanded(
            child: StaggeredAnimationWrapper(
              index: 1,
              child: OrderSummaryCard(
                items: items,
                onQuantityChanged: onQuantityChanged,
              ),
            ),
          ),
          if (bottom != null) bottomChild,
        ],
      ),
    );
  }
}