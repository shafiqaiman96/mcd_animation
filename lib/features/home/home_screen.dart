import 'dart:ui' show lerpDouble;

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
import 'home_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final HomeController _controller;

  // ── Animation ─────────────────────────────────────────────────────
  late final AnimationController _ctrl;

  /// Logo + greeting fade out (0 → 0.4)
  late final Animation<double> _headerFade;

  /// Greeting section height collapses (0 → 0.45)
  late final Animation<double> _headerSize;

  /// Back button fades in (0.35 → 0.75)
  late final Animation<double> _backFade;

  /// Products + title fade in (0.45 → 1.0)
  late final Animation<double> _productFade;

  /// Products slide up from slight offset (0.4 → 1.0)
  late final Animation<Offset> _productSlide;

  /// Category title fades in (0.5 → 0.9)
  late final Animation<double> _titleFade;

  // ── Lifecycle ─────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _controller = HomeController()..loadCategories();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _headerFade = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.4, curve: Curves.easeIn),
      ),
    );
    _headerSize = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.45, curve: Curves.easeInOut),
      ),
    );
    _backFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOut),
      ),
    );
    _productFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.45, 1.0, curve: Curves.easeOut),
      ),
    );
    _productSlide =
        Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
          ),
        );
    _titleFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.5, 0.9, curve: Curves.easeOut),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  // ── Interactions ──────────────────────────────────────────────────
  void _onCategoryTap(CategoryModel cat) {
    final bool alreadyExpanded = _ctrl.value > 0.5;
    _controller.selectCategory(cat);
    if (!alreadyExpanded) _ctrl.forward();
  }

  void _onBack() {
    _ctrl.reverse().then((_) {
      if (mounted) _controller.clearSelectedCategory();
    });
  }

  void _addToCart(OrderItemModel item) {
    _controller.addToCart(item);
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
        transitionsBuilder: (ctx, animation, _, child) => child,
      ),
    );
  }

  void _onQuantityChanged(OrderItemModel item, int delta) {
    _controller.updateQuantity(item, delta);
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
            // ── Left panel ──────────────────────────────────────────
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
                    // ── Header: "m" logo  ↔  Back button ──────────
                        AnimatedBuilder(
                          animation: _ctrl,
                          builder: (context, _) => SizedBox(
                            height: 48,
                            child: Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                            // Logo fades out
                                FadeTransition(
                                  opacity: _headerFade,
                                  child: StaggeredAnimationWrapper(
                                    index: 0,
                                    child: Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(
                                              alpha: 0.05,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: const Center(
                                        child: Text(
                                          'm',
                                          style: TextStyle(
                                            fontSize: 32,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.mcdonaldsYellow,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            // Back button fades in
                                FadeTransition(
                                  opacity: _backFade,
                                  child: GestureDetector(
                                    onTap: _onBack,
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
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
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
                              ],
                            ),
                          ),
                        ),

                    // ── Greeting: collapses + fades ────────────────
                        SizeTransition(
                          sizeFactor: _headerSize,
                          axisAlignment: -1,
                          child: FadeTransition(
                            opacity: _headerFade,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 32),
                                StaggeredAnimationWrapper(
                                  index: 1,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Hey,',
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge
                                            ?.copyWith(
                                              color: AppColors.textBlack,
                                              fontSize: 42,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        "what's up?",
                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge
                                            ?.copyWith(
                                              color: AppColors.textBlack,
                                              fontSize: 42,
                                              fontWeight: FontWeight.w400,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),

                    // ── Main content area ──────────────────────────
                    // LayoutBuilder gives us the exact available height so
                    // we can animate the category grid from full-height →
                    // compact, and slide the products up from below.
                        Expanded(
                          child: _controller.categoriesLoading
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.mcdonaldsYellow,
                                    strokeWidth: 2,
                                  ),
                                )
                              : LayoutBuilder(
                                  builder: (context, constraints) {
                                    final availH = constraints.maxHeight;

                                    return AnimatedBuilder(
                                      animation: _ctrl,
                                      builder: (context, _) {
                                        final t = _ctrl.value;
                                        final eased = Curves.easeInOut.transform(t);

                                        final gridH = lerpDouble(
                                          availH,
                                          availH * 0.4,
                                          eased,
                                        )!;

                                        final spacing = lerpDouble(16, 8, eased)!;
                                        final imageH = lerpDouble(70, 40, eased)!;
                                        final iconSz = lerpDouble(48, 32, eased)!;
                                        final fontSz = lerpDouble(13, 11, eased)!;
                                        final aspectRatio = lerpDouble(
                                          0.85,
                                          1.3,
                                          eased,
                                        )!;

                                        return Stack(
                                          children: [
                                        // ── Category grid (always top) ────
                                            Positioned(
                                              top: 0,
                                              left: 0,
                                              right: 0,
                                              height: gridH,
                                              child: GridView.builder(
                                                physics:
                                                    const BouncingScrollPhysics(),
                                                itemCount: _controller.categories.length,
                                                gridDelegate:
                                                    SliverGridDelegateWithFixedCrossAxisCount(
                                                      crossAxisCount: 2,
                                                      crossAxisSpacing: spacing,
                                                      mainAxisSpacing: spacing,
                                                      childAspectRatio: aspectRatio,
                                                    ),
                                                itemBuilder: (context, index) {
                                                  final cat = _controller.categories[index];
                                              // Unselected cards fade from
                                              // category colour → light grey
                                                  final unselectedColor = eased > 0
                                                      ? Color.lerp(
                                                          cat.color,
                                                          const Color(0xFFF2F2F2),
                                                          (eased * 2).clamp(
                                                            0.0,
                                                            1.0,
                                                          ),
                                                        )
                                                      : null;
                                                  return CategoryCard(
                                                    category: cat,
                                                    isSelected:
                                                        _controller.selectedCategory?.id ==
                                                        cat.id,
                                                    unselectedColor: unselectedColor,
                                                    onTap: () => _onCategoryTap(cat),
                                                    imageHeight: imageH,
                                                    iconSize: iconSz,
                                                    labelFontSize: fontSz,
                                                  );
                                                },
                                              ),
                                            ),

                                        // ── Products (slides up as grid shrinks)
                                            Positioned(
                                              top: gridH,
                                              left: 0,
                                              right: 0,
                                              bottom: 0,
                                              child: FadeTransition(
                                                opacity: _productFade,
                                                child: SlideTransition(
                                                  position: _productSlide,
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment.start,
                                                    children: [
                                                  // Category title
                                                      if (_controller.selectedCategory != null)
                                                        FadeTransition(
                                                          opacity: _titleFade,
                                                          child: Padding(
                                                            padding:
                                                                const EdgeInsets.only(
                                                                  top: 16,
                                                                  bottom: 12,
                                                                ),
                                                            child: Text(
                                                              _controller.selectedCategory!.name,
                                                              style: Theme.of(context)
                                                                  .textTheme
                                                                  .displayLarge
                                                                  ?.copyWith(
                                                                    color: AppColors.textBlack,
                                                                    fontSize: 40,
                                                                    fontWeight:
                                                                        FontWeight.w800,
                                                                    height: 1.1,
                                                                  ),
                                                            ),
                                                          ),
                                                        ),

                                                  // Products grid
                                                      Expanded(
                                                        child: _controller.productsLoading
                                                            ? const Center(
                                                                child: CircularProgressIndicator(
                                                                  color: AppColors.mcdonaldsYellow,
                                                                  strokeWidth: 2,
                                                                ),
                                                              )
                                                            : GridView.builder(
                                                                physics:
                                                                    const BouncingScrollPhysics(),
                                                                gridDelegate:
                                                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                                                      crossAxisCount: 3,
                                                                      crossAxisSpacing: 12,
                                                                      mainAxisSpacing: 24,
                                                                      childAspectRatio: 0.7,
                                                                    ),
                                                                itemCount: _controller.products.length,
                                                                itemBuilder: (context, index) {
                                                                  return ProductCard(
                                                                    product: _controller.products[index],
                                                                    onTap: () => _showProductDetail(
                                                                      _controller.products[index],
                                                                    ),
                                                                  );
                                                                },
                                                              ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),

            // ── Right sidebar ────────────────────────────────────────
                Container(width: 1, color: Colors.grey.withValues(alpha: 0.2)),
                Expanded(
                  flex: 30,
                  child: OrderSidebar(
                    items: _controller.orderItems,
                    onQuantityChanged: _onQuantityChanged,
                    bottomSection: _controller.orderItems.isEmpty
                        ? null
                        : Padding(
                            padding: const EdgeInsets.only(top: 8, bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textGray,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  '\$${_controller.total.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textBlack,
                                  ),
                                ),
                              ],
                            ),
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
