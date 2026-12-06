import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniminute/data/cart.dart';
import 'package:uniminute/data/mock_data.dart';
import 'package:uniminute/data/orders.dart';
import 'package:uniminute/data/session.dart';
import 'package:uniminute/screens/cart_screen.dart';
import 'package:uniminute/screens/order_placed_screen.dart';
import 'package:uniminute/theme.dart';

Product _product(String id) => allProducts.firstWhere((p) => p.id == id);

/// Spec §5 cart seed: Veg Biryani ×2, Fresh Milk 1L ×1.
/// Subtotal ₹566, delivery ₹25, total ₹591.
void _seedCart() {
  cartStore.add(_product('p6'), qty: 2);
  cartStore.add(_product('p5'), qty: 1);
}

/// Phone-sized test viewport (390x844 logical, 2x DPR).
Future<void> pumpCart(
  WidgetTester tester, {
  List<Address>? addressesOverride,
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: uniminuteTheme(),
      home: CartScreen(addressesOverride: addressesOverride),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scroll [finder] into view inside the cart's ListView (payment
/// cards, CTA and the Change button sit below the fold at 390x844).
Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    cartStore.clear();
    sessionStore.signedIn.value = true;
  });
  tearDown(() {
    cartStore.clear();
    sessionStore.signedIn.value = true;
  });

  test('orders model: placeOrder labels, ref format, mock orders', () {
    final order = placeOrder(
      lines: [CartLine(product: _product('p6'), quantity: 2)],
      total: 523,
      payment: 'razorpay',
      address: mockAddresses.first,
    );
    expect(order.id, 'UM-7K2Q9X4R');
    expect(order.paymentLabel, 'Razorpay · paid online');
    expect(order.status, OrderStatus.received);
    expect(order.deliveryCode, '4821');
    expect(order.storeNames, ['Spice Kitchen']);
    expect(order.itemCount, 2);

    final cod = placeOrder(
      lines: [CartLine(product: _product('p5'), quantity: 1)],
      total: 93,
      payment: 'cod',
      address: mockAddresses.first,
    );
    expect(cod.paymentLabel, 'Cash on Delivery · due at the door');

    expect(mockOrders.length, 3);
    expect(mockOrders[0].status, OrderStatus.delivered);
    expect(mockOrders[1].status, OrderStatus.onTheWay);
    expect(mockOrders[2].status, OrderStatus.received);
    for (final mock in mockOrders) {
      expect(mock.id, startsWith('UM-'));
      expect(mock.id.length, 11);
    }
    expect(OrderStatus.received.label, 'Waiting for store acceptance');
    expect(OrderStatus.onTheWay.label, 'On the way');

    expect(deliveryCharge, 25);
    expect(mockAddresses.length, 2);
    expect(mockAddresses.first.label, 'Home');
    expect(mockAddresses.first.isDefault, true);
    expect(mockAddresses.first.summary,
        'Hostel B, Room 214, Lovely Professional University, Phagwara 144411');
    expect(defaultMockAddress, mockAddresses.first);
  });

  test('session store defaults signed in, signs out and back in', () {
    expect(sessionStore.signedIn.value, true);
    expect(sessionStore.userName, 'Aarav Sharma');
    sessionStore.signOut();
    expect(sessionStore.signedIn.value, false);
    sessionStore.signIn();
    expect(sessionStore.signedIn.value, true);
  });

  testWidgets('empty cart shows empty state and Start shopping pops',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: uniminuteTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CartScreen(),
                    ),
                  );
                },
                child: const Text('Open cart'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open cart'));
    await tester.pumpAndSettle();

    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(
      find.text('Find something you love from stores near you.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Start shopping'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsNothing);
    expect(find.text('Open cart'), findsOneWidget);
  });

  testWidgets('seeded lines render rows, summary and total',
      (tester) async {
    _seedCart();
    await pumpCart(tester);

    expect(find.text('3 items'), findsOneWidget);
    expect(find.text('Veg Biryani'), findsOneWidget);
    expect(find.text('Spice Kitchen'), findsOneWidget);
    expect(find.text('Fresh Milk 1L'), findsOneWidget);
    expect(find.text('Nature Fresh'), findsOneWidget);
    // Line totals: 249×2 and 68×1.
    expect(find.text('₹498'), findsOneWidget);
    expect(find.text('₹68'), findsWidgets);
    // Unit prices.
    expect(find.text('₹249 each'), findsOneWidget);
    expect(find.text('₹68 each'), findsOneWidget);
    // Discounted milk: struck line MRP + peach badge.
    expect(find.text('MRP ₹79'), findsOneWidget);
    expect(find.text('14% OFF'), findsOneWidget);
    // Deliver to (default address).
    expect(find.text('Deliver to'), findsOneWidget);
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(
      find.text(
        'Hostel B, Room 214, Lovely Professional University, Phagwara 144411',
      ),
      findsOneWidget,
    );
    expect(find.text('+91 98765 43210'), findsOneWidget);
    expect(find.text('Change'), findsOneWidget);
    // Summary.
    expect(find.text('Order Summary'), findsOneWidget);
    expect(find.text('Sub Total (3 items)'), findsOneWidget);
    expect(find.text('₹566'), findsOneWidget);
    expect(find.text('Delivery'), findsOneWidget);
    expect(find.text('₹25'), findsOneWidget);
    expect(find.text('Arrives in about 12 mins'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    final total = tester.widget<Text>(find.byKey(const ValueKey('cart-total-591')));
    expect(total.data, '₹591');
    expect(total.style!.fontSize, 27);
    expect(total.style!.fontFamily, AppText.displayFont);
    // Payment default + CTA.
    expect(find.text('Razorpay'), findsOneWidget);
    expect(find.text('Pay online'), findsOneWidget);
    expect(find.text('Cash on Delivery'), findsOneWidget);
    expect(find.text('Pay on arrival'), findsOneWidget);
    // Payment titles must wrap, never truncate, at 390px.
    for (final title in ['Razorpay', 'Cash on Delivery']) {
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(title),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
    }
    expect(find.text('Continue with Razorpay · ₹591'), findsOneWidget);
  });

  testWidgets('options line shows chosen options strong', (tester) async {
    cartStore.add(
      _product('p1'),
      qty: 1,
      options: const {'Colour': 'Brown', 'Size': 'M'},
    );
    await pumpCart(tester);

    expect(find.text('Colour: Brown · Size: M'), findsOneWidget);
    expect(find.text('1 item'), findsOneWidget);
  });

  testWidgets('stepper increments and decrements, total cross-fades',
      (tester) async {
    _seedCart();
    await pumpCart(tester);

    await tester.tap(find.byKey(const ValueKey('cart-inc-p6')));
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
    expect(find.text('₹747'), findsOneWidget);
    expect(find.text('Continue with Razorpay · ₹840'), findsOneWidget);

    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Continue with Razorpay · ₹591'), findsOneWidget);
  });

  testWidgets('bin at qty 1 removes the row with fade + collapse',
      (tester) async {
    cartStore.add(_product('p5'), qty: 1);
    await pumpCart(tester);

    expect(cartStore.count.value, 1);
    // At qty 1 the minus is a red bin.
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Fresh Milk 1L'), findsNothing);
    expect(cartStore.count.value, 0);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('plus is capped at stock cap 10', (tester) async {
    cartStore.add(_product('p3'), qty: 10);
    await pumpCart(tester);

    expect(find.text('10'), findsOneWidget);
    final plus = tester.widget<IconButton>(
      find.byKey(const ValueKey('cart-inc-p3')),
    );
    expect(plus.onPressed, isNull);
    expect(find.byTooltip('That is all the shop has'), findsOneWidget);
  });

  testWidgets('over-cap line is trimmed on open with the toast',
      (tester) async {
    cartStore.add(_product('p3'), qty: 12);
    await pumpCart(tester);

    expect(
      find.text(
        'Only some of "Wireless Headphones" is left — we reduced it to what the shop has.',
      ),
      findsOneWidget,
    );
    expect(cartStore.qtyOf(_product('p3')), 10);
  });

  testWidgets('COD switches the CTA label', (tester) async {
    _seedCart();
    await pumpCart(tester);

    await _scrollTo(tester, find.byKey(const ValueKey('payment-cod')));
    await tester.tap(find.byKey(const ValueKey('payment-cod')));
    await tester.pumpAndSettle();
    expect(
      find.text('Continue with Cash on Delivery · ₹591'),
      findsOneWidget,
    );
    expect(find.text('Continue with Razorpay · ₹591'), findsNothing);
  });

  testWidgets('place order clears the cart and opens Order placed',
      (tester) async {
    _seedCart();
    await pumpCart(tester);

    await _scrollTo(tester, find.text('Continue with Razorpay · ₹591'));
    await tester.tap(find.text('Continue with Razorpay · ₹591'));
    await tester.pump();
    expect(find.text('Placing your order…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(cartStore.count.value, 0);
    expect(find.byType(OrderPlacedScreen), findsOneWidget);
    final placed = tester.widget<OrderPlacedScreen>(
      find.byType(OrderPlacedScreen),
    );
    expect(placed.order.id, 'UM-7K2Q9X4R');
    expect(placed.order.total, 591);
    expect(placed.order.paymentLabel, 'Razorpay · paid online');
  });

  testWidgets('signed out shows Sign in to place order → Login screen',
      (tester) async {
    sessionStore.signOut();
    _seedCart();
    await pumpCart(tester);

    expect(find.text('Sign in to place order'), findsOneWidget);
    expect(find.text('Razorpay'), findsNothing);
    await _scrollTo(tester, find.text('Sign in to place order'));
    await tester.tap(find.text('Sign in to place order'));
    await tester.pumpAndSettle();
    expect(find.text('Log in or sign up'), findsOneWidget);
  });

  testWidgets('no address disables the CTA and blocks placing',
      (tester) async {
    _seedCart();
    await pumpCart(tester, addressesOverride: const []);

    expect(find.text('Add address'), findsOneWidget);
    expect(
      find.text('Choose a delivery address before placing your order.'),
      findsOneWidget,
    );
    await _scrollTo(tester, find.text('Continue with Razorpay · ₹591'));
    await tester.tap(find.text('Continue with Razorpay · ₹591'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(OrderPlacedScreen), findsNothing);
    expect(cartStore.count.value, 3);
  });

  testWidgets('Change opens the Addresses placeholder', (tester) async {
    _seedCart();
    await pumpCart(tester);

    await _scrollTo(tester, find.text('Change'));
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    expect(find.text('Addresses arrives in the next push'), findsOneWidget);
  });

  testWidgets('Cart golden at 390x844', (tester) async {
    _seedCart();
    await pumpCart(tester);

    await expectLater(
      find.byType(CartScreen),
      matchesGoldenFile('goldens/cart_390x844.png'),
    );
  });
}
