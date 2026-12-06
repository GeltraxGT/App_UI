import 'package:flutter/foundation.dart';

import 'mock_data.dart';

/// A line in the basket: a product, a quantity, and the options the
/// buyer picked for it (empty when the product has no options).
class CartLine {
  const CartLine({
    required this.product,
    required this.quantity,
    this.options = const {},
  });

  final Product product;
  final int quantity;

  /// Option group name -> picked value, e.g. {'Colour': 'Brown'}.
  final Map<String, String> options;

  int get lineTotal => product.price * quantity;

  CartLine copyWith({int? quantity, Map<String, String>? options}) {
    return CartLine(
      product: product,
      quantity: quantity ?? this.quantity,
      options: options ?? this.options,
    );
  }
}

bool _sameOptions(Map<String, String> a, Map<String, String> b) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) return false;
  }
  return true;
}

/// The basket. No packages, no provider — a plain top-level store
/// with a [ValueNotifier] count so the Home bottom nav and the
/// Product detail top bar can show the live cart count.
///
/// Lines are keyed by product + chosen options, so the same product
/// in two sizes is two lines.
class CartStore {
  final List<CartLine> _lines = [];

  /// Total quantity across all lines.
  final ValueNotifier<int> count = ValueNotifier<int>(0);

  List<CartLine> get lines => List.unmodifiable(_lines);

  int get subtotal => _lines.fold(0, (n, line) => n + line.lineTotal);

  int _indexOf(Product product, Map<String, String> options) {
    for (var i = 0; i < _lines.length; i++) {
      final line = _lines[i];
      if (line.product.id == product.id &&
          _sameOptions(line.options, options)) {
        return i;
      }
    }
    return -1;
  }

  void _notify() {
    count.value = _lines.fold(0, (n, line) => n + line.quantity);
  }

  void add(Product product, {int qty = 1, Map<String, String> options = const {}}) {
    final index = _indexOf(product, options);
    if (index == -1) {
      _lines.add(CartLine(product: product, quantity: qty, options: Map.of(options)));
    } else {
      _lines[index] = _lines[index].copyWith(
        quantity: _lines[index].quantity + qty,
      );
    }
    _notify();
  }

  /// Remove the whole line for [product] + [options], if present.
  void remove(Product product, {Map<String, String> options = const {}}) {
    final index = _indexOf(product, options);
    if (index != -1) {
      _lines.removeAt(index);
      _notify();
    }
  }

  /// Set the quantity of one line; 0 removes the line.
  void setQty(
    Product product,
    int qty, {
    Map<String, String> options = const {},
  }) {
    final index = _indexOf(product, options);
    if (index == -1) return;
    if (qty <= 0) {
      _lines.removeAt(index);
    } else {
      _lines[index] = _lines[index].copyWith(quantity: qty);
    }
    _notify();
  }

  int qtyOf(Product product, {Map<String, String> options = const {}}) {
    final index = _indexOf(product, options);
    return index == -1 ? 0 : _lines[index].quantity;
  }

  void clear() {
    _lines.clear();
    _notify();
  }
}

/// The app-wide basket.
final cartStore = CartStore();
