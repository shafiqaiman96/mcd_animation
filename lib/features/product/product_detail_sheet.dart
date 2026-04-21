import 'dart:math';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/models/product_model.dart';
import '../../shared/models/order_item_model.dart';

/// Full-screen overlay with circular reveal from the product card tap position.
class ProductDetailSheet extends StatefulWidget {
  final ProductModel product;
  final void Function(OrderItemModel item) onAddToCart;

  const ProductDetailSheet({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductDetailSheet> createState() => _ProductDetailSheetState();
}

class _ProductDetailSheetState extends State<ProductDetailSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  // Radial circle reveal (0–67% of the timeline)
  late final Animation<double> _reveal;
  // Name / price / quantity (45–85%)
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  // "Customize" button staggered 200ms later (65–100%)
  late final Animation<double> _customizeFade;
  late final Animation<Offset> _customizeSlide;

  int _quantity = 1;
  // When true, the hero tag switches to 'cart-${id}' so the icon flies to the sidebar
  bool _flyingToCart = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _reveal = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.55, curve: Curves.fastOutSlowIn),
    );

    _contentFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.5, 0.9, curve: Curves.easeOut),
      ),
    );

    _contentSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
          ),
        );

    _customizeFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );

    _customizeSlide =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _ctrl,
            curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
          ),
        );

    _ctrl.forward().then((_) {
      // Tactile "snap" when sheet fully arrives
      HapticFeedback.mediumImpact();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    await _ctrl.reverse(from: 0.6);
    if (mounted) Navigator.of(context).pop();
  }

  Widget _productImage({required double size}) {
    if (widget.product.imageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: CachedNetworkImage(
          imageUrl: widget.product.imageUrl!,
          fit: BoxFit.contain,
          placeholder: (_, _) => Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                color: AppColors.mcdonaldsYellow,
              ),
            ),
          ),
          errorWidget: (_, _, _) =>
              Icon(widget.product.icon, size: size, color: AppColors.textBlack),
        ),
      );
    }
    return Icon(widget.product.icon, size: size, color: AppColors.textBlack);
  }

  Future<void> _handleDone() async {
    final item = OrderItemModel(
      id: widget.product.id,
      name: widget.product.name.replaceAll('\n', ' '),
      price: widget.product.price,
      icon: widget.product.icon,
      imageUrl: widget.product.imageUrl,
      quantity: _quantity,
    );
    // 1. Tell the parent to add/update item → sidebar rebuilds with Hero destination
    widget.onAddToCart(item);
    // 2. Switch this sheet's hero tag to match the sidebar destination
    setState(() => _flyingToCart = true);
    // 3. Wait one frame so the sidebar Hero is in the widget tree
    await Future.microtask(() {});
    // 4. Pop — Flutter matches hero tags and flies the icon to the sidebar
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // Sheet occupies the bottom 80 % of screen
    final sheetTop = size.height * 0.2;

    // Convert the global screen center into sheet-local coordinates
    final localCenter = Offset(size.width / 2, (size.height / 2) - sheetTop);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Stack(
          children: [
            // ── Blurred + dimmed backdrop ──────────────────────────────
            Positioned.fill(
              child: GestureDetector(
                onTap: _dismiss,
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: _reveal.value * 8,
                    sigmaY: _reveal.value * 8,
                  ),
                  child: Container(
                    color: Colors.black.withValues(alpha: _reveal.value * 0.12),
                  ),
                ),
              ),
            ),

            // ── Radial-reveal sheet ────────────────────────────────────
            Positioned(
              top: sheetTop,
              left: 0,
              right: 0,
              bottom: 0,
              child: AnimatedOpacity(
                opacity: _flyingToCart ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: ClipPath(
                  clipper: _CircleRevealClipper(
                    progress: _reveal.value,
                    localCenter: localCenter,
                  ),
                  child: Material(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    child: _buildContent(context),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // Close button — top center
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Center(
              child: GestureDetector(
                onTap: _dismiss,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.cardWhite,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 18),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Product image — large, free-floating, no card background
          Hero(
            tag: _flyingToCart
                ? 'cart-${widget.product.id}'
                : 'product-${widget.product.id}',
            flightShuttleBuilder:
                (flightCtx, animation, direction, fromCtx, toCtx) {
                  final scale = Tween<double>(begin: 0.6, end: 1.0).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: direction == HeroFlightDirection.push
                          ? Curves.elasticOut
                          : Curves.easeIn,
                    ),
                  );
                  return ScaleTransition(
                    scale: scale,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardWhite,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: _productImage(size: 64),
                    ),
                  );
                },
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(24),
              ),
              child: _productImage(size: 64),
            ),
          ),
          const SizedBox(height: 24),

          // Name + Price
          FadeTransition(
            opacity: _contentFade,
            child: SlideTransition(
              position: _contentSlide,
              child: Column(
                children: [
                  Text(
                    widget.product.name.replaceAll('\n', ' '),
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(fontSize: 28),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$ ${widget.product.price.toStringAsFixed(2)}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.mcdonaldsYellow,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Quantity selector
          FadeTransition(
            opacity: _contentFade,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _QuantityButton(
                  icon: Icons.remove,
                  onTap: () => setState(() {
                    if (_quantity > 1) _quantity--;
                  }),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    '$_quantity',
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(fontSize: 32),
                  ),
                ),
                _QuantityButton(
                  icon: Icons.add,
                  onTap: () => setState(() => _quantity++),
                  color: AppColors.mcdonaldsYellow,
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),

          // Action buttons — "Customize" delayed by ~200ms
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Row(
              children: [
                Expanded(
                  child: FadeTransition(
                    opacity: _customizeFade,
                    child: SlideTransition(
                      position: _customizeSlide,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Center(
                          child: Text(
                            'Customize',
                            style: Theme.of(
                              context,
                            ).textTheme.titleLarge?.copyWith(fontSize: 16),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FadeTransition(
                    opacity: _contentFade,
                    child: SlideTransition(
                      position: _contentSlide,
                      child: GestureDetector(
                        onTap: _handleDone,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          decoration: BoxDecoration(
                            color: AppColors.mcdonaldsYellow,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Center(
                            child: Text(
                              'Done',
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(fontSize: 16),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Combo suggestion — also staggered with Customize
          FadeTransition(
            opacity: _customizeFade,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardWhite,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Text(
                    'Combo\nMeal',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.lunch_dining, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Crispy Chicken\nDeluxe',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontSize: 12, height: 1.2),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              '\$ 4.79',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.badgeRed,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                '20% off',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// Clips to a circle that expands from [localCenter] to fully reveal the widget.
class _CircleRevealClipper extends CustomClipper<Path> {
  final double progress;
  final Offset localCenter;

  const _CircleRevealClipper({
    required this.progress,
    required this.localCenter,
  });

  @override
  Path getClip(Size size) {
    if (progress >= 1.0) {
      return Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    }

    // Radius needed to reach the furthest corner from the tap origin
    final maxRadius = [
      Offset(0, 0),
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ].map((c) => (c - localCenter).distance).reduce(max);

    return Path()..addOval(
      Rect.fromCircle(center: localCenter, radius: maxRadius * progress),
    );
  }

  @override
  bool shouldReclip(_CircleRevealClipper old) =>
      old.progress != progress || old.localCenter != localCenter;
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _QuantityButton({required this.icon, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: color ?? AppColors.cardWhite,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}
