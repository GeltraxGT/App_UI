import 'dart:async';

import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../theme.dart';

/// Network photo with the img-ground placeholder + error fallback.
/// Used by product cards, store cards and department discs anywhere an
/// image may fail (tests, offline). [icon] is drawn centred when there
/// is no URL or the load fails.
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({
    super.key,
    this.imageUrl,
    this.assetPath,
    this.icon,
    this.fit = BoxFit.cover,
  });

  final String? imageUrl;
  final String? assetPath;
  final IconData? icon;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (assetPath != null) {
      return Image.asset(
        assetPath!,
        fit: fit,
        errorBuilder: (_, _, _) => _fallback(),
      );
    }
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _fallback();
    }
    return Image.network(
      imageUrl!,
      fit: fit,
      loadingBuilder: (_, child, progress) {
        if (progress == null) return child;
        return _fallback();
      },
      errorBuilder: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppColors.imgGround,
      alignment: Alignment.center,
      child: Icon(
        // Web `storeImage` fallback: image-off glyph, 24px, muted.
        icon ?? Icons.broken_image_outlined,
        size: 24,
        color: AppColors.muted,
      ),
    );
  }
}

/// The §3 product card (web `card.templ`): image above a fixed 112px
/// meta block — name 13px/500 (1 line), price 18px/700 ₹ (card.templ; the
/// tailwind type scale says 17, the rendered template governs), then when
/// discounted the "M.R.P. ₹X" line and a lime/40 "% OFF" badge; a stock
/// note only for exceptions ("Store closed today" warning / "Out of
/// stock" danger / "Only N left" warning) and it can sit alongside the
/// badge. Heart = 27px disc in a 44px target (translucent surface,
/// no shadow; 17px heart, strong when unfilled, danger when saved).
/// Quick-add = 34px lime-gradient disc in a 44px target, only on
/// products with no options; tick for 1.4s after add; grey when the
/// store is closed or the product is out of stock (web `QuickAdd`).
///
/// Tapping the card does nothing yet — the product detail screen is
/// push 4. [onAdd] fires on quick-add; [isSaved]/[onToggleSaved] drive
/// the heart. [width] fixes the card width in horizontal rails; in
/// grids leave it null and let the grid size the card.
class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.width,
    this.isSaved = false,
    this.onToggleSaved,
    this.onAdd,
    this.onTap,
    this.heroTag,
  });

  final Product product;
  final double? width;
  final bool isSaved;
  final VoidCallback? onToggleSaved;
  final VoidCallback? onAdd;

  /// Tap on the card body (not the heart / quick-add) — opens the
  /// Product detail screen (push 4).
  final VoidCallback? onTap;

  /// Hero tag for the card image; the image is wrapped in a
  /// Hero(tag: heroTag) ONLY when this is non-null.
  final String? heroTag;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _justAdded = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  void _handleAdd() {
    widget.onAdd?.call();
    _resetTimer?.cancel();
    setState(() => _justAdded = true);
    _resetTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _justAdded = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final discount = product.discountPercent;
    // Web `QuickAdd`: out when the store is closed or stock is zero.
    final out = storeClosedFor(product.store) ||
        product.stockNote == 'Out of stock';
    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image with heart + quick-add overlaid. Web rail cards are
        // 166×306 with the image 194 tall above the 112px meta block.
        AspectRatio(
          aspectRatio: 166 / 194,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.def),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _cardImage(product),
                Positioned(
                  top: 4,
                  right: 4,
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: InkWell(
                        onTap: widget.onToggleSaved,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 27,
                          height: 27,
                          decoration: BoxDecoration(
                            color: AppColors.surface.withValues(alpha: 0.78),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            widget.isSaved
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 17,
                            color: widget.isSaved
                                ? AppColors.danger
                                : AppColors.strong,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (!product.hasOptions)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: InkWell(
                          onTap: out ? null : _handleAdd,
                          customBorder: const CircleBorder(),
                          child: Transform.scale(
                            scale: _justAdded ? 1.06 : 1.0,
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: out
                                      ? [
                                          const Color(0xFFF1F2EF),
                                          AppColors.track,
                                        ]
                                      : [
                                          const Color(0xFFE4F7B4),
                                          AppColors.lime,
                                        ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: Icon(
                                _justAdded ? Icons.check : Icons.add,
                                size: 17,
                                color: out
                                    ? AppColors.muted
                                    : AppColors.strong,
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
        ),
        // Fixed 112px meta block: name, price, M.R.P. line, % OFF
        // badge, then the stock note when one applies. The web card
        // has no store line in the meta block.
        SizedBox(
          height: 112,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: AppText.cardName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  formatRupees(product.price),
                  style: AppText.price,
                ),
                if (discount != null) ...[
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'M.R.P. '),
                        TextSpan(
                          text: formatRupees(product.mrp!),
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ),
                    style: AppText.small.copyWith(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lime.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(AppRadii.badge),
                    ),
                    child: Text(
                      '$discount% OFF',
                      style: AppText.cardNote.copyWith(
                        fontSize: 12,
                        color: AppColors.strong,
                      ),
                    ),
                  ),
                ],
                if (product.stockNote != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    product.stockNote!,
                    style: AppText.cardNote.copyWith(
                      color: product.stockNote == 'Out of stock'
                          ? AppColors.danger
                          : AppColors.warning,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );

    if (widget.width != null) {
      return SizedBox(
        width: widget.width,
        child: GestureDetector(onTap: widget.onTap, child: card),
      );
    }
    return GestureDetector(onTap: widget.onTap, child: card);
  }

  /// Card image, wrapped in a Hero only when a heroTag was passed.
  Widget _cardImage(Product product) {
    final photo = NetworkPhoto(
      imageUrl: product.imageUrl,
      icon: Icons.restaurant_outlined,
    );
    if (widget.heroTag == null) return photo;
    return Hero(tag: widget.heroTag!, child: photo);
  }
}
