import 'dart:async';

import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/mock_data.dart';
import '../data/orders.dart';
import '../data/session.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets/press_scale.dart';
import '../widgets/product_card.dart';
import '../widgets/screen_header.dart';
import 'login_screen.dart';
import 'order_placed_screen.dart';

/// Stock cap for a cart line: the "Only N left" note when present,
/// else 10 when no stock data. (INVENTED cap — no seed stock data;
/// same rule as the Product detail stepper.)
int stockCapFor(Product product) {
  final note = product.stockNote;
  if (note != null && note.startsWith('Only ')) {
    final n = int.tryParse(note.split(' ')[1]);
    if (n != null) return n;
  }
  return 10;
}

enum _Payment { razorpay, cod }

/// Cart — `GET /cart`, spec §1.7. Web `templates/pages/cart.templ` +
/// `templates/components/cart/*` govern: ScreenHeader "My Cart",
/// the empty state, "N item(s)", cart rows (88px photo, store, name,
/// options, struck MRP + peach "% OFF" badge, line total, divider,
/// "₹X each" + qty controls with a red bin at qty 1), the "Deliver
/// to" card, the "Order Summary" card (subtotal, delivery + the
/// "Arrives in about 12 mins" note, total 27px serif), the payment
/// radios, and the CTA ("Continue with Razorpay · `₹<total>`" /
/// "Continue with Cash on Delivery · `₹<total>`" / "Placing your
/// order…" while busy / "Sign in to place order" when signed out).
/// There is no separate checkout page — checkout IS this screen.
///
/// [addressesOverride] is a test seam only: the app always uses
/// [mockAddresses]. Tests pass an empty list to cover the
/// no-address (CTA disabled) state.
class CartScreen extends StatefulWidget {
  const CartScreen({super.key, this.addressesOverride});

  final List<Address>? addressesOverride;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  _Payment _payment = _Payment.razorpay;
  bool _placing = false;

  /// Checkout error banner ("Your order was not placed" + message,
  /// spec §1.7). The mock place-order never fails, so this stays
  /// null; the banner exists for the real checkout to fill in.
  String? _error;

  bool get _reducedMotion => MediaQuery.of(context).accessibleNavigation;

  Duration _anim(int ms) =>
      _reducedMotion ? Duration.zero : Duration(milliseconds: ms);

  List<Address> get _addresses => widget.addressesOverride ?? mockAddresses;

  Address? get _address {
    for (final address in _addresses) {
      if (address.isDefault) return address;
    }
    return _addresses.isEmpty ? null : _addresses.first;
  }

  int get _itemCount => cartStore.count.value;

  int get _total => cartStore.subtotal + deliveryCharge;

  /// Lines whose quantity exceeds what the shop has (web
  /// `CartShortfall`). Opening the cart trims those lines (see
  /// [initState]), so this is normally 0 — it is the guard that
  /// disables the CTA with the short-stock message.
  int get _shortCount => cartStore.lines
      .where((line) => line.quantity > stockCapFor(line.product))
      .length;

  @override
  void initState() {
    super.initState();
    // Trimmed-stock toast (web `cartPage`): lines over the stock cap
    // are reduced to what the shop has once the page is up, with a
    // SnackBar naming the trimmed item.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final trimmed = <String>[];
      for (final line in List.of(cartStore.lines)) {
        final cap = stockCapFor(line.product);
        if (line.quantity > cap) {
          cartStore.setQty(line.product, cap, options: line.options);
          trimmed.add(line.product.name);
        }
      }
      if (trimmed.isNotEmpty && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              trimmed.length == 1
                  ? 'Only some of "${trimmed.first}" is left — we reduced it to what the shop has.'
                  : 'Some items ran low. We reduced them to what the shop has.',
            ),
          ),
        );
      }
    });
  }

  void _openComingSoon(String tab) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ComingSoonScreen(tab: tab)),
    );
  }

  Future<void> _placeOrder() async {
    final address = _address;
    if (_placing || address == null || _shortCount > 0) return;
    setState(() => _placing = true);
    // Mock 800ms delay — the real Razorpay / COD submit goes here.
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final order = placeOrder(
      lines: List.of(cartStore.lines),
      total: _total,
      payment: _payment == _Payment.cod ? 'cod' : 'razorpay',
      address: address,
    );
    cartStore.clear();
    setState(() => _placing = false);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OrderPlacedScreen(order: order),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'My Cart'),
            if (_error != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadii.small),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your order was not placed',
                      style: TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.danger,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _error!,
                      style: AppText.body.copyWith(color: AppColors.danger),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: cartStore.count,
                builder: (context, _, _) {
                  final lines = cartStore.lines;
                  if (lines.isEmpty) return _emptyState();
                  return ValueListenableBuilder<bool>(
                    valueListenable: sessionStore.signedIn,
                    builder: (context, signedIn, _) {
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(20, 1, 20, 24),
                        children: [
                          Text(
                            _itemCount == 1
                                ? '1 item'
                                : '$_itemCount items',
                            key: const ValueKey('cart-items-heading'),
                            style: AppText.section,
                          ),
                          const SizedBox(height: 16),
                          for (final line in lines)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _CartRow(
                                key: ValueKey(
                                  'cart-row-${line.product.id}-'
                                  '${line.options.entries.map((e) => '${e.key}=${e.value}').join(',')}',
                                ),
                                line: line,
                                disabled: _placing,
                              ),
                            ),
                          const SizedBox(height: 4),
                          _deliverToCard(),
                          const SizedBox(height: 16),
                          _summaryCard(signedIn),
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
    );
  }

  /// Empty state (spec §1.7, verbatim): "Your cart is empty" /
  /// "Find something you love from stores near you." / "Start
  /// shopping" → pops back to Home.
  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.shopping_basket_outlined,
              size: 38,
              color: AppColors.strong,
            ),
            const SizedBox(height: 16),
            Text(
              'Your cart is empty',
              style: AppText.display.copyWith(fontSize: 32),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 7),
            const Text(
              'Find something you love from stores near you.',
              style: AppText.bodyMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            PressScale(
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.forest,
                  borderRadius: BorderRadius.circular(23),
                  boxShadow: AppShadows.tactile,
                ),
                child: const Text(
                  'Start shopping',
                  style: TextStyle(
                    fontFamily: AppText.uiFont,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// "Deliver to" card (web `DeliveryAddress`): name, "Line, City
  /// Pincode", phone; "Add address" (when none) or "Change" →
  /// Addresses (screen 11).
  Widget _deliverToCard() {
    final address = _address;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.def),
        boxShadow: AppShadows.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_pin,
                size: 20,
                color: AppColors.text,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Deliver to',
                  style: TextStyle(
                    fontFamily: AppText.uiFont,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              InkWell(
                // TODO: wire to Addresses (screen 11).
                onTap: () => _openComingSoon('Addresses'),
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Text(
                    address == null ? 'Add address' : 'Change',
                    key: const ValueKey('deliver-to-action'),
                    style: const TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.strong,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (address != null) ...[
            const SizedBox(height: 8),
            Text(
              address.name,
              style: AppText.body.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(address.summary, style: AppText.bodyMuted),
            if (address.phone.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(address.phone, style: AppText.bodyMuted),
            ],
          ] else ...[
            const SizedBox(height: 8),
            const Text(
              'Choose a delivery address before placing your order.',
              style: AppText.bodyMuted,
            ),
          ],
        ],
      ),
    );
  }

  /// "Order Summary" card (web `Summary`): subtotal, delivery +
  /// the "Arrives in about 12 mins" note, divider, total 27px
  /// editorial serif, payment radios (signed in) and the CTA.
  Widget _summaryCard(bool signedIn) {
    final subtotal = cartStore.subtotal;
    final total = _total;
    final short = _shortCount;
    final noAddress = _address == null;
    final ctaEnabled = signedIn && !noAddress && short == 0 && !_placing;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.def),
        boxShadow: AppShadows.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Order Summary', style: AppText.section),
          const SizedBox(height: 12),
          _summaryRow(
            _itemCount == 1 ? 'Sub Total (1 item)' : 'Sub Total ($_itemCount items)',
            formatRupees(subtotal),
            bold: false,
          ),
          const SizedBox(height: 4),
          _summaryRow('Delivery', formatRupees(deliveryCharge), bold: false),
          const SizedBox(height: 2),
          Row(
            children: [
              const Icon(Icons.schedule, size: 13, color: AppColors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Arrives in about $deliveryEta',
                  style: AppText.bodyMuted.copyWith(fontSize: 14.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.track),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontFamily: AppText.uiFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              // Summary total cross-fades on change (150ms).
              AnimatedSwitcher(
                duration: _anim(150),
                transitionBuilder: (child, animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: Text(
                  formatRupees(total),
                  key: ValueKey('cart-total-$total'),
                  style: AppText.display.copyWith(fontSize: 27),
                ),
              ),
            ],
          ),
          if (signedIn) ...[
            const SizedBox(height: 14),
            const Text(
              'Payment method',
              style: TextStyle(
                fontFamily: AppText.uiFont,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _paymentOption(
                    key: const ValueKey('payment-razorpay'),
                    value: _Payment.razorpay,
                    icon: Icons.shield_outlined,
                    title: 'Razorpay',
                    subtitle: 'Pay online',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _paymentOption(
                    key: const ValueKey('payment-cod'),
                    value: _Payment.cod,
                    icon: Icons.payments_outlined,
                    title: 'Cash on Delivery',
                    subtitle: 'Pay on arrival',
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          PressScale(
            onTap: signedIn
                ? (ctaEnabled ? _placeOrder : null)
                // Signed out: the CTA goes to the real Login screen.
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LoginScreen(next: '/cart'),
                      ),
                    );
                  },
            child: Container(
              key: const ValueKey('cart-cta'),
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.forest.withValues(
                  alpha: (signedIn && !ctaEnabled) ? 0.5 : 1.0,
                ),
                borderRadius: BorderRadius.circular(23),
                boxShadow: AppShadows.tactile,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_placing)
                    const SizedBox(
                      width: 15,
                      height: 15,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  else
                    Icon(
                      _payment == _Payment.cod && signedIn
                          ? Icons.payments_outlined
                          : Icons.shield_outlined,
                      size: 17,
                      color: Colors.white.withValues(
                        alpha: (signedIn && !ctaEnabled) ? 0.5 : 1.0,
                      ),
                    ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _placing
                          ? 'Placing your order…'
                          : !signedIn
                              ? 'Sign in to place order'
                              : _payment == _Payment.cod
                                  ? 'Continue with Cash on Delivery · ${formatRupees(total)}'
                                  : 'Continue with Razorpay · ${formatRupees(total)}',
                      style: TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(
                          alpha: (signedIn && !ctaEnabled) ? 0.5 : 1.0,
                        ),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (short > 0)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                short == 1
                    ? '1 item is short on stock. Lower its quantity or remove it to place your order.'
                    : '$short items are short on stock. Lower their quantity or remove them to place your order.',
                style: AppText.body.copyWith(color: AppColors.danger),
              ),
            ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value, {required bool bold}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: bold
                ? AppText.body.copyWith(fontWeight: FontWeight.w600)
                : AppText.bodyMuted.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: bold
              ? AppText.display.copyWith(fontSize: 27)
              : AppText.body.copyWith(fontSize: 14),
        ),
      ],
    );
  }

  /// One payment radio card: selected = strong bg, white text;
  /// unselected = canvas bg. The ring-and-dot at the card's end is
  /// the radio indicator; the whole card is the tap target.
  Widget _paymentOption({
    required Key key,
    required _Payment value,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = _payment == value;
    return PressScale(
      onTap: _placing ? null : () => setState(() => _payment = value),
      child: Container(
        key: key,
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.strong : AppColors.canvas,
          borderRadius: BorderRadius.circular(AppRadii.small),
          boxShadow: selected ? AppShadows.surface : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: selected ? Colors.white : AppColors.strong,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: AppText.uiFont,
                      fontSize: 12,
                      color: selected
                          ? Colors.white.withValues(alpha: 0.75)
                          : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            // Radio dot: ring + filled centre when selected. (A
            // `Radio` widget would do this, but its groupValue /
            // onChanged API is deprecated in favour of RadioGroup;
            // the card itself is the tap target via PressScale.)
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected
                      ? Colors.white
                      : AppColors.muted.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// One cart row (web `cart.Item`): 88px photo, store (12px muted),
/// name 16px semibold (3 lines), chosen options (strong,
/// "Name: Value · …"), struck MRP + peach "% OFF" badge if
/// discounted, line total 20px; divider; "₹X each" + qty controls
/// (minus → red bin at qty 1 to remove, plus lime, capped at stock).
///
/// Removal fades + collapses over 200ms, then drops the line from
/// the cart. The quantity number cross-fades on change (150ms); the
/// minus → red bin morph animates over 200ms (same pattern as the
/// Product detail stepper).
class _CartRow extends StatefulWidget {
  const _CartRow({super.key, required this.line, required this.disabled});

  final CartLine line;
  final bool disabled;

  @override
  State<_CartRow> createState() => _CartRowState();
}

class _CartRowState extends State<_CartRow> {
  bool _removing = false;
  Timer? _removeTimer;

  @override
  void dispose() {
    _removeTimer?.cancel();
    super.dispose();
  }

  bool get _reducedMotion => MediaQuery.of(context).accessibleNavigation;

  Duration _anim(int ms) =>
      _reducedMotion ? Duration.zero : Duration(milliseconds: ms);

  void _removeLine() {
    if (_removing) return;
    setState(() => _removing = true);
    _removeTimer = Timer(_anim(200), () {
      cartStore.remove(widget.line.product, options: widget.line.options);
    });
  }

  void _onMinus() {
    if (widget.disabled) return;
    final qty = widget.line.quantity;
    if (qty <= 1) {
      _removeLine();
    } else {
      cartStore.setQty(
        widget.line.product,
        qty - 1,
        options: widget.line.options,
      );
    }
  }

  void _onPlus() {
    if (widget.disabled) return;
    final qty = widget.line.quantity;
    final cap = stockCapFor(widget.line.product);
    if (qty >= cap) return;
    cartStore.setQty(
      widget.line.product,
      qty + 1,
      options: widget.line.options,
    );
  }

  @override
  Widget build(BuildContext context) {
    final line = widget.line;
    final product = line.product;
    final discount = product.discountPercent;
    final cap = stockCapFor(product);
    final atCap = line.quantity >= cap;
    final optionsText = line.options.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(' · ');

    final card = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadii.def),
        boxShadow: AppShadows.surface,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.small),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: NetworkPhoto(
                    imageUrl: product.imageUrl,
                    icon: Icons.restaurant_outlined,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.store,
                      style: AppText.bodyMuted.copyWith(fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (optionsText.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        optionsText,
                        style: AppText.body.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.strong,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    if (product.mrp != null && discount != null)
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'MRP ${formatRupees(product.mrp! * line.quantity)}',
                              style: AppText.priceMrp.copyWith(fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.peach,
                              borderRadius: BorderRadius.circular(
                                AppRadii.badge,
                              ),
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
                      ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupees(line.lineTotal),
                      key: ValueKey('cart-line-total-${product.id}'),
                      style: const TextStyle(
                        fontFamily: AppText.uiFont,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.track),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${formatRupees(product.price)} each',
                  style: AppText.bodyMuted.copyWith(fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: 44,
                height: 44,
                child: AnimatedSwitcher(
                  duration: _anim(200),
                  child: line.quantity == 1
                      ? IconButton(
                          key: const ValueKey('stepper-bin'),
                          onPressed: widget.disabled ? null : _onMinus,
                          icon: const Icon(Icons.delete_outline, size: 20),
                          color: AppColors.danger,
                          tooltip: 'Remove item',
                        )
                      : IconButton(
                          key: const ValueKey('stepper-minus'),
                          onPressed: widget.disabled ? null : _onMinus,
                          icon: const Icon(Icons.remove, size: 20),
                          color: AppColors.text,
                          tooltip: 'Decrease quantity',
                        ),
                ),
              ),
              // Quantity cross-fade (150ms).
              AnimatedSwitcher(
                duration: _anim(150),
                transitionBuilder: (child, animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: Text(
                  '${line.quantity}',
                  key: ValueKey(
                    'cart-qty-${product.id}-${line.quantity}',
                  ),
                  style: const TextStyle(
                    fontFamily: AppText.uiFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 44,
                height: 44,
                child: Container(
                  decoration: BoxDecoration(
                    color: atCap ? AppColors.track : AppColors.lime,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    key: ValueKey('cart-inc-${product.id}'),
                    onPressed: (widget.disabled || atCap) ? null : _onPlus,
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
        ],
      ),
    );

    // Row removal: fade + collapse (200ms), then the line leaves
    // the cart. Reduced motion: no fade/collapse, instant removal
    // still waits the (zero) timer so the store update is uniform.
    return AnimatedOpacity(
      opacity: _removing ? 0.0 : 1.0,
      duration: _anim(200),
      child: AnimatedSize(
        duration: _anim(200),
        curve: Curves.easeOut,
        alignment: Alignment.topCenter,
        child: _removing
            ? const SizedBox(width: double.infinity, height: 0)
            : card,
      ),
    );
  }
}
