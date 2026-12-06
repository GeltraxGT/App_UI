import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/mock_data.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets/press_scale.dart';
import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'search_screen.dart';
import 'store_screen.dart';

/// One written review. (INVENTED — the seed carries no reviews; spec
/// §5. The review summary "4.5 ★ (12)" is likewise invented: 12 total
/// ratings, of which the 1–2 reviews below are the written ones shown.)
class _Review {
  const _Review({
    required this.name,
    required this.date,
    required this.rating,
    required this.text,
  });

  final String name;

  /// "2 Jan 2006" format (web `r.At.Format("2 Jan 2006")`).
  final String date;
  final int rating;
  final String text;
}

/// (INVENTED) 1–2 written reviews per catalogue product. Food dishes
/// have none — they show "No reviews yet" and the empty state.
const Map<String, List<_Review>> _inventedReviews = {
  'p1': [
    _Review(
      name: 'Aarav Sharma',
      date: '12 Nov 2026',
      rating: 5,
      text: 'Great fit and the washed denim looks even better in person.',
    ),
    _Review(
      name: 'Meera Kaur',
      date: '28 Oct 2026',
      rating: 4,
      text: 'Boxy in a good way. Runs a touch large — size down if unsure.',
    ),
  ],
  'p2': [
    _Review(
      name: 'Rohan Verma',
      date: '3 Nov 2026',
      rating: 4,
      text: 'Comfortable all day, the insole is properly cushioned.',
    ),
  ],
  'p3': [
    _Review(
      name: 'Sana Sheikh',
      date: '21 Nov 2026',
      rating: 5,
      text: 'Battery easily lasts the week and the sound is clean.',
    ),
    _Review(
      name: 'Kabir Singh',
      date: '9 Nov 2026',
      rating: 4,
      text: 'Solid for the price. A little tight over long sessions.',
    ),
  ],
  'p4': [
    _Review(
      name: 'Ishita Rao',
      date: '15 Nov 2026',
      rating: 5,
      text: 'Seven days of battery, as promised. Step counting is accurate.',
    ),
  ],
  'p5': [
    _Review(
      name: 'Dev Patel',
      date: '30 Nov 2026',
      rating: 5,
      text: 'Always fresh, delivered cold. The 1L pack lasts us two days.',
    ),
    _Review(
      name: 'Ananya Iyer',
      date: '18 Nov 2026',
      rating: 4,
      text: 'Good full-cream milk, no complaints on quality.',
    ),
  ],
  'p6': [
    _Review(
      name: 'Yash Gupta',
      date: '25 Nov 2026',
      rating: 5,
      text: 'Properly spiced and still hot on arrival. Generous portion.',
    ),
  ],
  'p7': [
    _Review(
      name: 'Priya Nair',
      date: '20 Nov 2026',
      rating: 4,
      text: 'Beautifully packed — the handwritten card is a lovely touch.',
    ),
  ],
  'p8': [
    _Review(
      name: 'Kavya Menon',
      date: '14 Nov 2026',
      rating: 5,
      text: 'Stays put for hours and the shade is exactly as shown.',
    ),
  ],
};

/// One rival offer for the "Local vendors" section.
class _VendorOffer {
  const _VendorOffer({required this.store, required this.price});

  final String store;
  final int price;
}

/// Real offers from spec §5 (the product's own store is the
/// "Compared with" baseline, not a row). No offers for other products.
List<_VendorOffer> _vendorOffersFor(String productId) {
  switch (productId) {
    case 'p1':
      return const [_VendorOffer(store: 'Urban Threads', price: 1699)];
    case 'p3':
      return const [_VendorOffer(store: 'TechnoWorld', price: 2299)];
    case 'p5':
      return const [
        _VendorOffer(store: 'FreshMart', price: 66),
        _VendorOffer(store: 'Daily Basket', price: 70),
      ];
    default:
      return const [];
  }
}

/// One option group: chips for choice options, swatches for colours.
/// Nothing is preselected.
class _OptionGroup {
  const _OptionGroup({
    required this.name,
    required this.values,
    this.isColour = false,
    this.hexes = const {},
  });

  final String name;
  final List<String> values;
  final bool isColour;

  /// Colour name -> hex, from the 20 spec presets (spec §5).
  final Map<String, Color> hexes;
}

/// (INVENTED) options — the seed marks p1/p2 as having options but
/// carries no option values. p1: colour swatches (black, blue, brown,
/// grey — from the 20 spec presets) + size chips S/M/L/XL. p2: size
/// chips UK 6/7/8/9/10. p4/p8 carry hasOptions: false in the mock data
/// (spec §5: options are specified for p1/p2 only), so they have no
/// pickers either.
List<_OptionGroup> _optionsFor(String productId) {
  switch (productId) {
    case 'p1':
      return const [
        _OptionGroup(
          name: 'Colour',
          values: ['Black', 'Blue', 'Brown', 'Grey'],
          isColour: true,
          hexes: {
            'Black': Color(0xFF111111),
            'Blue': Color(0xFF1E88E5),
            'Brown': Color(0xFF6D4C41),
            'Grey': Color(0xFF9E9E9E),
          },
        ),
        _OptionGroup(
          name: 'Size',
          values: ['S', 'M', 'L', 'XL'],
        ),
      ];
    case 'p2':
      return const [
        _OptionGroup(
          name: 'Size',
          values: ['UK 6', 'UK 7', 'UK 8', 'UK 9', 'UK 10'],
        ),
      ];
    default:
      return const [];
  }
}

/// Product detail — `GET /p/{id}`, spec §1.4. Web
/// `templates/pages/product.templ` + `components/product/*` govern:
/// forest mobile top bar, store link + review summary, 16px semibold
/// name, swipeable gallery (max 480px, dots + arrows only when >1
/// photo, 56px forest discount disc, heart), 28px serif total with
/// struck M.R.P. + peach "% OFF" + "You save ₹X", unit line,
/// availability line, quantity stepper (red bin at qty 1), option
/// pickers with nothing preselected, "About this product" (29px
/// serif, 16px/1.6, max 65ch), "Customer reviews", "Local vendors",
/// fixed bottom Buy Bar ("Add to Cart" secondary + "Buy Now"
/// primary, "Closed today" when closed).
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.heroTag,
  });

  final Product product;

  /// Hero tag shared with the ProductCard that opened this screen
  /// (`home-rail-<id>`, `home-grid-<id>` or `store-<id>`).
  final String heroTag;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final PageController _galleryController = PageController();
  int _qty = 1;
  int _page = 0;
  late bool _saved;
  final Map<String, String> _picks = {};

  /// True once this product + these options are in the cart.
  bool _added = false;

  /// Add-to-cart success flip (250ms animation, shown ~1.4s).
  bool _justAdded = false;
  Timer? _successTimer;

  @override
  void initState() {
    super.initState();
    _saved = savedProductIds.contains(widget.product.id);
  }

  @override
  void dispose() {
    _galleryController.dispose();
    _successTimer?.cancel();
    super.dispose();
  }

  Product get _product => widget.product;

  bool get _closed => storeClosedFor(_product.store);

  bool get _outOfStock => _product.stockNote == 'Out of stock';

  /// Stock cap for the stepper: the "Only N left" note when present,
  /// else 10 when no stock data. (INVENTED cap — no seed stock data.)
  int get _stockCap {
    final note = _product.stockNote;
    if (note != null && note.startsWith('Only ')) {
      final n = int.tryParse(note.split(' ')[1]);
      if (n != null) return n;
    }
    return 10;
  }

  List<_OptionGroup> get _options => _optionsFor(_product.id);

  /// First required option not yet picked, or null when all are picked.
  String? get _missingOption {
    for (final group in _options) {
      if (!_picks.containsKey(group.name)) return group.name;
    }
    return null;
  }

  List<_Review> get _reviews => _inventedReviews[_product.id] ?? const [];

  /// Catalogue products carry the invented aggregate summary;
  /// food dishes (no reviews) show "No reviews yet".
  bool get _hasReviewSummary => _product.id.startsWith('p');

  List<_VendorOffer> get _offers => _vendorOffersFor(_product.id);

  bool get _reducedMotion => MediaQuery.of(context).accessibleNavigation;

  Duration _anim(int ms) =>
      _reducedMotion ? Duration.zero : Duration(milliseconds: ms);

  int get _total => _product.price * _qty;

  String get _availability {
    if (_closed) return 'Store closed today · opens again tomorrow';
    if (_outOfStock) return 'Currently out of stock';
    // "Only N left" stock note -> "<N> available" (spec §1.4 fourth
    // case; same parse `_stockCap` already does).
    final note = _product.stockNote;
    if (note != null && note.startsWith('Only ')) {
      final n = int.tryParse(note.split(' ')[1]);
      if (n != null) return '$n available';
    }
    return 'Availability confirmed at checkout';
  }

  Shop _shopForProduct() {
    for (final shop in shops) {
      if (shop.name == _product.store) return shop;
    }
    // Rival/seed stores named only in offers (e.g. TechnoWorld,
    // Nature Fresh) have no Shop entry — build one from the product
    // so "Visit <store>" still opens a storefront.
    return Shop(
      id: _product.store.toLowerCase().replaceAll(' ', '-'),
      name: _product.store,
      tagline: '',
      tab: _product.tab,
    );
  }

  void _openComingSoon(String tab) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ComingSoonScreen(tab: tab)),
    );
  }

  void _openStore() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StoreScreen(shop: _shopForProduct()),
      ),
    );
  }

  void _addToCart() {
    if (_missingOption != null || _closed || _outOfStock) return;
    cartStore.add(_product, qty: _qty, options: Map.of(_picks));
    _successTimer?.cancel();
    setState(() {
      _added = true;
      _justAdded = true;
    });
    _successTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _justAdded = false);
    });
  }

  void _buyNow() {
    if (_missingOption != null || _closed || _outOfStock) return;
    cartStore.add(_product, qty: _qty, options: Map.of(_picks));
    _added = true;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const CartScreen()),
    );
  }

  /// Minus at qty 1 is a red bin: tapping it returns to the
  /// un-added state (removes the line from the cart when added).
  void _onMinus() {
    if (_qty > 1) {
      setState(() => _qty -= 1);
      return;
    }
    if (_added) {
      cartStore.remove(_product, options: Map.of(_picks));
      setState(() => _added = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    final discount = product.discountPercent;
    final photos = <String?>[product.imageUrl];
    return Scaffold(
      body: Column(
        children: [
          _topBar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _storeAndReviews(),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 1, 16, 0),
                    child: Text(
                      product.name,
                      key: const ValueKey('product-name'),
                      style: const TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 16,
                        height: 23 / 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _gallery(photos, discount),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _priceRow(discount),
                        _unitLine(),
                        const SizedBox(height: 16),
                        Text(
                          _availability,
                          style: AppText.body.copyWith(
                            fontSize: 15,
                            height: 22 / 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.strong,
                          ),
                        ),
                        const SizedBox(height: 32),
                        _stepper(),
                        for (final group in _options) _optionPicker(group),
                        const SizedBox(height: 40),
                        Text(
                          'About this product',
                          style: AppText.display.copyWith(fontSize: 29),
                        ),
                        const SizedBox(height: 12),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 650),
                          child: Text(
                            product.description.isEmpty
                                ? 'Product details have not been provided by the store.'
                                : product.description,
                            style: AppText.bodyMuted.copyWith(
                              fontSize: 16,
                              height: 1.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        _reviewsSection(),
                        if (_offers.isNotEmpty) ...[
                          const SizedBox(height: 40),
                          _vendorsSection(),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buyBar(),
    );
  }

  /// Forest top bar: back button, search field "Search Uniminute",
  /// cart icon with the live count from cartStore.
  Widget _topBar() {
    return Container(
      color: AppColors.forest,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, size: 20),
                color: Colors.white,
                tooltip: 'Back',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: PressScale(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SearchScreen(),
                    ),
                  );
                },
                child: Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.search,
                        size: 20,
                        color: AppColors.strong,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Search Uniminute',
                          style: AppText.body.copyWith(
                            fontSize: 16,
                            color: AppColors.muted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder<int>(
              valueListenable: cartStore.count,
              builder: (context, count, _) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: IconButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const CartScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 20,
                        ),
                        color: Colors.white,
                        tooltip: 'Open cart',
                      ),
                    ),
                    if (count > 0)
                      Positioned(
                        right: 2,
                        top: 2,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          decoration: const BoxDecoration(
                            color: AppColors.peach,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              fontFamily: AppText.uiFont,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  /// "Visit `<store>`" link + review summary, then the product name
  /// below (web `StoreAndReviews` + mobile h1).
  Widget _storeAndReviews() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: const ValueKey('visit-store'),
              onTap: _openStore,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Visit ${_product.store}',
                  style: const TextStyle(
                    fontFamily: AppText.uiFont,
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.strong,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          if (_hasReviewSummary)
            Text(
              '4.5 ★ (12)',
              key: const ValueKey('review-summary'),
              style: const TextStyle(
                fontFamily: AppText.uiFont,
                fontSize: 13,
                color: AppColors.strong,
              ),
            )
          else
            const Text(
              'No reviews yet',
              style: TextStyle(
                fontFamily: AppText.uiFont,
                fontSize: 13,
                color: AppColors.muted,
              ),
            ),
        ],
      ),
    );
  }

  /// Gallery: swipeable photos, max 480px tall, discount disc on the
  /// photo, heart top-right. Dots + prev/next arrows only when >1
  /// photo (a product has 1 seed photo, so normally a single image).
  /// Hero on the gallery image with the passed heroTag. Gallery page
  /// change: the incoming photo fades in + scales slightly (200ms).
  Widget _gallery(List<String?> photos, int? discount) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width < 480 ? width : 480.0;
        return Container(
          color: AppColors.surface,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PageView.builder(
                controller: _galleryController,
                itemCount: photos.length,
                onPageChanged: (page) => setState(() => _page = page),
                itemBuilder: (context, index) {
                  final photo = _GalleryPhoto(
                    key: ValueKey('gallery-photo-$index-$_page'),
                    imageUrl: photos[index],
                    productName: _product.name,
                    index: index,
                    total: photos.length,
                    reducedMotion: _reducedMotion,
                  );
                  return Hero(
                    tag: widget.heroTag,
                    child: photo,
                  );
                },
              ),
              if (discount != null)
                Positioned(
                  left: 16,
                  top: 16,
                  child: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.strong,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '$discount% off',
                      style: const TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 14,
                        height: 16 / 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              Positioned(
                right: 12,
                top: 12,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: InkWell(
                      key: const ValueKey('save-heart'),
                      onTap: () => setState(() => _saved = !_saved),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          boxShadow: AppShadows.tactile,
                        ),
                        // Heart pop scale on save/unsave (200ms):
                        // the icon scales 1.3 -> 1.0 on each toggle.
                        child: TweenAnimationBuilder<double>(
                          key: ValueKey('heart-pop-$_saved'),
                          tween: Tween(begin: 1.3, end: 1.0),
                          duration: _anim(200),
                          builder: (context, scale, child) {
                            return Transform.scale(
                              scale: scale,
                              child: child,
                            );
                          },
                          child: Icon(
                            _saved ? Icons.favorite : Icons.favorite_border,
                            size: 20,
                            color: _saved
                                ? AppColors.danger
                                : AppColors.strong,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (photos.length > 1)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 8,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _galleryArrow(
                        Icons.chevron_left,
                        'Previous image',
                        _page == 0
                            ? null
                            : () => _galleryController.previousPage(
                                  duration: _anim(200),
                                  curve: Curves.easeOut,
                                ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < photos.length; i++)
                            Container(
                              width: 6,
                              height: 6,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              decoration: BoxDecoration(
                                color: _page == i
                                    ? AppColors.strong
                                    : AppColors.track,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      _galleryArrow(
                        Icons.chevron_right,
                        'Next image',
                        _page == photos.length - 1
                            ? null
                            : () => _galleryController.nextPage(
                                  duration: _anim(200),
                                  curve: Curves.easeOut,
                                ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _galleryArrow(IconData icon, String label, VoidCallback? onPressed) {
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        color: AppColors.strong,
        tooltip: label,
      ),
    );
  }

  /// Price row: total 28px editorial serif, struck "M.R.P. ₹X",
  /// peach badge "% OFF", "You save ₹X" (strong).
  Widget _priceRow(int? discount) {
    final product = _product;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            Text(
              formatRupees(_total),
              key: const ValueKey('product-total'),
              style: AppText.display.copyWith(fontSize: 28),
            ),
            if (product.mrp != null && discount != null) ...[
              Text(
                'M.R.P. ${formatRupees(product.mrp!)}',
                style: const TextStyle(
                  fontFamily: AppText.uiFont,
                  fontSize: 14,
                  color: AppColors.muted,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.peach,
                  borderRadius: BorderRadius.circular(AppRadii.badge),
                  boxShadow: AppShadows.badge,
                ),
                child: Text(
                  '$discount% OFF',
                  style: const TextStyle(
                    fontFamily: AppText.uiFont,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ],
        ),
        if (product.mrp != null && product.mrp! > product.price) ...[
          const SizedBox(height: 8),
          Text(
            'You save ${formatRupees((product.mrp! - product.price) * _qty)}',
            style: AppText.body.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.strong,
            ),
          ),
        ],
      ],
    );
  }

  /// Unit line: "From ₹X" when options, else "N × ₹X each" when
  /// quantity > 1 (hidden at qty 1 with no options, per the web).
  Widget _unitLine() {
    String? text;
    if (_options.isNotEmpty) {
      text = 'From ${formatRupees(_product.price)}';
    } else if (_qty > 1) {
      text = '$_qty × ${formatRupees(_product.price)} each';
    }
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        text,
        key: const ValueKey('unit-line'),
        style: AppText.bodyMuted.copyWith(fontSize: 15, height: 22 / 15),
      ),
    );
  }

  /// Quantity stepper: minus (surface, greys at 1), count, plus
  /// (lime, greys at stock cap). At qty 1, minus becomes a red bin.
  /// The quantity number cross-fades on change (AnimatedSwitcher,
  /// 150ms); the minus -> red bin morph animates over 200ms.
  Widget _stepper() {
    final atCap = _qty >= _stockCap;
    return Row(
      children: [
        const Text(
          'Quantity',
          style: TextStyle(
            fontFamily: AppText.uiFont,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppShadows.surface,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: AnimatedSwitcher(
                    duration: _anim(200),
                    child: _qty == 1
                        ? IconButton(
                            key: const ValueKey('stepper-bin'),
                            onPressed: _onMinus,
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 20,
                            ),
                            color: AppColors.danger,
                            tooltip: 'Remove from cart',
                          )
                        : IconButton(
                            key: const ValueKey('stepper-minus'),
                            onPressed: _onMinus,
                            icon: const Icon(Icons.remove, size: 20),
                            color: AppColors.text,
                            tooltip: 'Decrease quantity',
                          ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: _anim(150),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: child,
                    );
                  },
                  child: Text(
                    '$_qty',
                    key: ValueKey('qty-$_qty'),
                    style: const TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
                SizedBox(
                  width: 44,
                  height: 44,
                  child: Container(
                    decoration: BoxDecoration(
                      color: atCap ? AppColors.track : AppColors.lime,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: atCap
                          ? null
                          : () => setState(() => _qty += 1),
                      icon: const Icon(Icons.add, size: 20),
                      color: atCap ? AppColors.muted : AppColors.strong,
                      tooltip: atCap
                          ? 'That is all the shop has'
                          : 'Increase quantity',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Option picker: chips for choice options, colour swatches for
  /// colour options. Nothing preselected — the Add button reads
  /// "Choose `<option>`" until every required option is picked.
  Widget _optionPicker(_OptionGroup group) {
    final picked = _picks[group.name];
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                group.name,
                style: const TextStyle(
                  fontFamily: AppText.uiFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              if (picked != null) ...[
                const SizedBox(width: 8),
                Text(
                  picked,
                  style: AppText.bodyMuted.copyWith(fontSize: 13),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final value in group.values)
                _OptionChip(
                  key: ValueKey('option-${group.name}-$value'),
                  label: value,
                  swatch: group.isColour ? group.hexes[value] : null,
                  selected: picked == value,
                  onTap: () => setState(() => _picks[group.name] = value),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reviewsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer reviews',
          style: TextStyle(
            fontFamily: AppText.uiFont,
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        if (_reviews.isEmpty) ...[
          const SizedBox(height: 8),
          const Text(
            'No written reviews yet. Reviews from completed orders will appear here.',
            style: TextStyle(
              fontFamily: AppText.uiFont,
              fontSize: 15,
              height: 24 / 15,
              color: AppColors.muted,
            ),
          ),
        ] else ...[
          for (final review in _reviews) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.small),
                boxShadow: AppShadows.surface,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _Stars(rating: review.rating),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          review.name,
                          style: const TextStyle(
                            fontFamily: AppText.uiFont,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '· ${review.date}',
                        style: AppText.bodyMuted.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                  if (review.text.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      review.text,
                      style: AppText.body.copyWith(
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }

  /// "Local vendors": real offers from spec §5, "Compared with ₹X at
  /// `<store>`", "Compare all" -> Compare (screen 16, placeholder).
  Widget _vendorsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Local vendors',
                style: AppText.display.copyWith(fontSize: 29),
              ),
            ),
            const SizedBox(width: 10),
            PressScale(
              onTap: () {
                // TODO: wire to CompareScreen after screen 16.
                _openComingSoon('Compare');
              },
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(23),
                  boxShadow: AppShadows.tactile,
                ),
                child: const Center(
                  child: Text(
                    'Compare all',
                    key: ValueKey('compare-all'),
                    style: TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.strong,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          'Compared with ${formatRupees(_product.price)} at ${_product.store}',
          style: AppText.bodyMuted.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 10),
        for (final offer in _offers)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadii.small),
                boxShadow: AppShadows.surface,
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppColors.track,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.store_outlined,
                      size: 18,
                      color: AppColors.strong,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.store,
                          style: const TextStyle(
                            fontFamily: AppText.uiFont,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Text(
                          'Same product',
                          style: TextStyle(
                            fontFamily: AppText.uiFont,
                            fontSize: 11,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupees(offer.price),
                        style: const TextStyle(
                          fontFamily: AppText.uiFont,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        _priceDiffLabel(offer.price - _product.price),
                        style: TextStyle(
                          fontFamily: AppText.uiFont,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: offer.price < _product.price
                              ? AppColors.strong
                              : offer.price > _product.price
                                  ? AppColors.danger
                                  : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _priceDiffLabel(int diff) {
    if (diff > 0) return '${formatRupees(diff)} more';
    if (diff < 0) return '${formatRupees(-diff)} less';
    return 'Same price';
  }

  /// Fixed bottom Buy Bar: "Add to Cart" (secondary) + "Buy Now"
  /// (primary; "Closed today" when the store is closed). Buy Now
  /// adds to the cart, then goes to Cart (screen 7, placeholder).
  /// Add-to-cart success state flip (250ms): the button flips to
  /// an "Added ✓" success state briefly.
  Widget _buyBar() {
    final missing = _missingOption;
    final canBuy = !_closed && !_outOfStock;
    final addLabel = missing != null
        ? 'Choose ${missing.toLowerCase()}'
        : _justAdded
            ? 'Added ✓'
            : 'Add to Cart';
    final addEnabled = canBuy && missing == null;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: PressScale(
                onTap: addEnabled ? _addToCart : null,
                child: AnimatedSwitcher(
                  duration: _anim(250),
                  // Real flip (250ms, rotationX): the old label flips
                  // away edge-on while the new one flips in. A fade
                  // is not a flip — the brief requires rotation.
                  transitionBuilder: (child, animation) {
                    return AnimatedBuilder(
                      animation: animation,
                      builder: (context, child) {
                        final angle =
                            (1 - animation.value) * math.pi / 2;
                        return Transform(
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.001)
                            ..rotateX(angle),
                          alignment: Alignment.center,
                          child: child,
                        );
                      },
                      child: child,
                    );
                  },
                  child: Container(
                    key: ValueKey('add-label-$addLabel'),
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _justAdded
                          ? AppColors.lime
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(23),
                      border: Border.all(color: AppColors.track),
                      boxShadow: AppShadows.tactile,
                    ),
                    child: Text(
                      addLabel,
                      key: const ValueKey('add-to-cart-label'),
                      style: TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: addEnabled || _justAdded
                            ? AppColors.strong
                            : AppColors.muted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PressScale(
                onTap: (canBuy && missing == null) ? _buyNow : null,
                child: Container(
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.forest,
                    borderRadius: BorderRadius.circular(23),
                    boxShadow: AppShadows.tactile,
                  ),
                  child: Text(
                    _closed ? 'Closed today' : 'Buy Now',
                    key: const ValueKey('buy-now-label'),
                    style: TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: (canBuy && missing == null)
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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

/// One gallery photo: fades in + scales slightly on arrival (200ms),
/// the gallery page-change animation. A null URL shows the
/// img-ground placeholder (web `image-off` fallback).
class _GalleryPhoto extends StatelessWidget {
  const _GalleryPhoto({
    super.key,
    required this.imageUrl,
    required this.productName,
    required this.index,
    required this.total,
    required this.reducedMotion,
  });

  final String? imageUrl;
  final String productName;
  final int index;
  final int total;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final photo = SizedBox.expand(
      child: NetworkPhoto(
        imageUrl: imageUrl,
        icon: Icons.broken_image_outlined,
        fit: BoxFit.contain,
      ),
    );
    if (reducedMotion) return photo;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 200),
      builder: (context, value, child) {
        return Opacity(
          opacity: 0.6 + 0.4 * value,
          child: Transform.scale(
            scale: 0.98 + 0.02 * value,
            child: child,
          ),
        );
      },
      child: photo,
    );
  }
}

/// One option chip (choice) or swatch chip (colour: 18px dot + name).
class _OptionChip extends StatelessWidget {
  const _OptionChip({
    super.key,
    required this.label,
    this.swatch,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color? swatch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.lime : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected ? AppColors.strong : Colors.transparent,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (swatch != null) ...[
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: swatch,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.black.withValues(alpha: 0.1)),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: const TextStyle(
                fontFamily: AppText.uiFont,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Star row for one review (web `ui.Stars`).
class _Stars extends StatelessWidget {
  const _Stars({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= rating ? Icons.star : Icons.star_border,
            size: 15,
            color: i <= rating ? AppColors.strong : AppColors.track,
          ),
      ],
    );
  }
}
