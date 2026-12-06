import 'cart.dart';
import 'mock_data.dart';

/// Order status — the stages of spec §1.13/§1.14. `received` is the
/// "Waiting for store acceptance" stage; the web calls it "received".
enum OrderStatus {
  received,
  accepted,
  onTheWay,
  delivered,
  rejected,
  cancelled,
  paymentIssue,
}

/// Display label for a status (spec §1.13, verbatim).
extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.received:
        return 'Waiting for store acceptance';
      case OrderStatus.accepted:
        return 'Accepted — being prepared';
      case OrderStatus.onTheWay:
        return 'On the way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.rejected:
        return 'Not accepted';
      case OrderStatus.cancelled:
        return 'Cancelled';
      case OrderStatus.paymentIssue:
        return 'Payment issue';
    }
  }
}

/// One placed order. Screens 8 (Order placed), 13 (Orders) and 14
/// (Order detail) reuse this file; keep it stable and documented.
///
/// `id` is the order reference: `UM-` + 8 chars from the base32
/// alphabet `23456789ABCDEFGHJKLMNPQRSTUVWXYZ`, never sequential
/// (spec §1, conventions).
class Order {
  const Order({
    required this.id,
    required this.lines,
    required this.total,
    required this.paymentLabel,
    required this.status,
    required this.placedAt,
    required this.address,
    this.deliveryCode,
    this.rejectionReason,
  });

  /// Order reference, e.g. 'UM-7K2Q9X4R'.
  final String id;

  /// The basket lines as placed (a snapshot — later cart edits do
  /// not touch them).
  final List<CartLine> lines;

  /// Stores the order came from, in first-appearance order.
  List<String> get storeNames {
    final seen = <String>[];
    for (final line in lines) {
      if (!seen.contains(line.product.store)) {
        seen.add(line.product.store);
      }
    }
    return seen;
  }

  /// Total paid / due, in whole rupees (subtotal + delivery charge).
  final int total;

  /// 'Razorpay · paid online' / 'Razorpay · payment incomplete' /
  /// 'Cash on Delivery · due at the door' (spec §1.13).
  final String paymentLabel;

  final OrderStatus status;

  final DateTime placedAt;

  /// The address the order is delivered to.
  final Address address;

  /// 4-digit code the rider asks for at the door, while the order is
  /// live (spec §1.8). Null once delivered / before it goes live.
  final String? deliveryCode;

  /// Why the shop did not take the order, or why it was cancelled.
  final String? rejectionReason;

  /// Total units across all lines.
  int get itemCount => lines.fold(0, (n, line) => n + line.quantity);

  /// True while the order can still move forward (spec §1.8/§1.14:
  /// the placed screen polls and the detail screen shows the
  /// delivery code only while live).
  bool get isLive =>
      status == OrderStatus.received ||
      status == OrderStatus.accepted ||
      status == OrderStatus.onTheWay;

  /// First line's product name, for "N × `<item>`" summaries.
  String get firstItemName => lines.isEmpty ? '' : lines.first.product.name;
}

/// The demo order ref used by [placeOrder] — (INVENTED, fixed mock
/// ref in the `UM-XXXXXXXX` format; the real backend derives refs
/// from a hash, so no two real orders share one).
const String demoOrderRef = 'UM-7K2Q9X4R';

/// Place an order from the cart: snapshot the lines, label the
/// payment, stamp it received, and hand back the order. The caller
/// (Cart screen) clears the cart after this returns.
Order placeOrder({
  required List<CartLine> lines,
  required int total,
  required String payment,
  required Address address,
}) {
  return Order(
    id: demoOrderRef,
    lines: List.of(lines),
    total: total,
    paymentLabel: payment == 'cod'
        ? 'Cash on Delivery · due at the door'
        : 'Razorpay · paid online',
    status: OrderStatus.received,
    placedAt: DateTime.now(),
    address: address,
    // (INVENTED — 4-digit delivery code, spec §5, Order placed).
    deliveryCode: '4821',
  );
}

/// 3 mock orders for the Orders (13) and Order detail (14) screens —
/// (INVENTED refs/statuses/dates, spec §5: one delivered, one on the
/// way, one waiting; real product/store names and real prices).
/// Totals are subtotal + the ₹25 delivery charge.
final List<Order> mockOrders = [
  Order(
    id: 'UM-3F8D2KQ7', // (INVENTED)
    lines: [
      CartLine(
        product: catalogueProducts.firstWhere((p) => p.id == 'p6'),
        quantity: 2,
      ),
      CartLine(
        product: catalogueProducts.firstWhere((p) => p.id == 'p5'),
        quantity: 1,
      ),
    ],
    total: 249 * 2 + 68 + deliveryCharge,
    paymentLabel: 'Razorpay · paid online',
    status: OrderStatus.delivered,
    placedAt: DateTime(2026, 12, 4, 19, 30), // (INVENTED)
    address: mockAddresses.first,
  ),
  Order(
    id: 'UM-9M4T6B2N', // (INVENTED)
    lines: [
      CartLine(
        product: catalogueProducts.firstWhere((p) => p.id == 'p3'),
        quantity: 1,
      ),
    ],
    total: 2499 + deliveryCharge,
    paymentLabel: 'Cash on Delivery · due at the door',
    status: OrderStatus.onTheWay,
    placedAt: DateTime(2026, 12, 5, 18, 20), // (INVENTED)
    address: mockAddresses.first,
    // (INVENTED — 4-digit delivery code, live order).
    deliveryCode: '7395',
  ),
  Order(
    id: 'UM-5K8P3D7R', // (INVENTED)
    lines: [
      CartLine(
        product: catalogueProducts.firstWhere((p) => p.id == 'p1'),
        quantity: 1,
        options: const {'Colour': 'Brown', 'Size': 'M'},
      ),
    ],
    total: 1799 + deliveryCharge,
    paymentLabel: 'Razorpay · paid online',
    status: OrderStatus.received,
    placedAt: DateTime(2026, 12, 6, 12, 5), // (INVENTED)
    address: mockAddresses.first,
  ),
];
