import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../shared/models/category_model.dart';
import '../../shared/models/order_item_model.dart';
import '../../shared/models/product_model.dart';
import '../../shared/widgets/category_card.dart';
import '../../shared/widgets/order_sidebar.dart';
import '../../shared/widgets/product_card.dart';
import '../../shared/widgets/staggered_animation_wrapper.dart';
import '../product/product_detail_sheet.dart';
import 'category_controller.dart';

class CategoryScreen extends StatefulWidget {
  final CategoryModel category;
  final List<CategoryModel> categories;
  final List<OrderItemModel> orderItems;
  final void Function(List<OrderItemModel>)? onOrderUpdated;
  final VoidCallback? onClose;

  const CategoryScreen({
    super.key,
    required this.category,
    required this.categories,
    required this.orderItems,
    this.onOrderUpdated,
    this.onClose,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late final CategoryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CategoryController(
      initialCategory: widget.category,
      initialOrderItems: widget.orderItems,
    )..loadInitial();
  }

  void _onCategorySelected(CategoryModel cat) {
    if (_controller.selectedCategory.id == cat.id) return;
    _controller.selectCategory(cat);
  }

  void _addToCart(OrderItemModel item) {
    _controller.addToCart(item);
    widget.onOrderUpdated?.call(_controller.orderItems.toList());
  }

  void _onQuantityChanged(OrderItemModel item, int delta) {
    _controller.updateQuantity(item, delta);
    widget.onOrderUpdated?.call(_controller.orderItems.toList());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showProductDetail(ProductModel product) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 600),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (ctx, animation, _) =>
            ProductDetailSheet(product: product, onAddToCart: _addToCart),
        // Sheet manages its own entrance animation; hero controller handles the icon flight
        transitionsBuilder: (ctx, animation, _, child) => child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            // Left Content Area
                Expanded(
                  flex: 70,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 20,
                      top: 16,
                      bottom: 16,
                      right: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    // Header with back button
                        StaggeredAnimationWrapper(
                          index: 0,
                          child: GestureDetector(
                            onTap: () {
                              if (widget.onClose != null) {
                                widget.onClose!();
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.arrow_back_ios,
                                  color: AppColors.textBlack,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Back',
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: AppColors.textBlack,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 18,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                    // Rest of scrolling content
                        Expanded(
                          child: CustomScrollView(
                            physics: const BouncingScrollPhysics(),
                            slivers: [
                          // Category chips (horizontal scroll)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 16),
                                  child: StaggeredAnimationWrapper(
                                    index: 1,
                                    child: SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height * 0.35,
                                      child: GridView.builder(
                                        physics: const BouncingScrollPhysics(),
                                        itemCount: widget.categories.length,
                                        gridDelegate:
                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              crossAxisSpacing: 8,
                                              mainAxisSpacing: 8,
                                              childAspectRatio: 1.3,
                                            ),
                                        itemBuilder: (context, index) {
                                          final cat = widget.categories[index];
                                          return CategoryCard(
                                            category: cat,
                                            isSelected:
                                                _controller.selectedCategory.id ==
                                                cat.id,
                                            onTap: () => _onCategorySelected(cat),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                          // Category Title
                              SliverToBoxAdapter(
                                child: StaggeredAnimationWrapper(
                                  index: 2,
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 24),
                                    child: Text(
                                      _controller.selectedCategory.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .displayLarge
                                          ?.copyWith(
                                            color: AppColors.textBlack,
                                            fontSize: 40,
                                            fontWeight: FontWeight.w800,
                                            height: 1.1,
                                          ),
                                    ),
                                  ),
                                ),
                              ),

                          // Products Grid
                              if (_controller.loading)
                                const SliverFillRemaining(
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.mcdonaldsYellow,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                )
                              else
                                SliverGrid(
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 3,
                                        crossAxisSpacing: 12,
                                        mainAxisSpacing: 24,
                                        childAspectRatio: 0.7,
                                      ),
                                  delegate: SliverChildBuilderDelegate((
                                    context,
                                    index,
                                  ) {
                                    return StaggeredAnimationWrapper(
                                      index: index + 3,
                                      child: ProductCard(
                                        product: _controller.products[index],
                                        onTap: () => _showProductDetail(
                                          _controller.products[index],
                                        ),
                                      ),
                                    );
                                  }, childCount: _controller.products.length),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

            // Right Sidebar (My Order)
                Container(width: 1, color: Colors.grey.withValues(alpha: 0.2)),
                Expanded(
                  flex: 30,
                  child: OrderSidebar(
                    items: _controller.orderItems,
                    onQuantityChanged: _onQuantityChanged,
                    animateBottomSection: true,
                    bottomSection: Column(
                      children: [
                        const SizedBox(height: 16),
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textGray,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${_controller.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textBlack,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          decoration: BoxDecoration(
                            color: AppColors.mcdonaldsYellow,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Center(
                            child: Text(
                              'Done',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textBlack,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
