import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniminute/data/cart.dart';
import 'package:uniminute/data/mock_data.dart';
import 'package:uniminute/screens/product_screen.dart';
import 'package:uniminute/theme.dart';

Product _product(String id) =>
    allProducts.firstWhere((p) => p.id == id);

/// Phone-sized test viewport (390x844 logical, 2x DPR).
Future<void> pumpProduct(
  WidgetTester tester,
  Product product, {
  String heroTag = 'test-hero',
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: uniminuteTheme(),
      home: ProductDetailScreen(product: product, heroTag: heroTag),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => cartStore.clear());
  tearDown(() => cartStore.clear());

  test('cart store adds, counts, totals and removes lines', () {
    final p1 = _product('p1');
    final p5 = _product('p5');
    expect(cartStore.count.value, 0);
    expect(cartStore.subtotal, 0);

    cartStore.add(p1, qty: 2, options: const {'Colour': 'Brown'});
    expect(cartStore.count.value, 2);
    expect(cartStore.subtotal, 1799 * 2);

    // Same product + same options merges; different options is a
    // second line.
    cartStore.add(p1, qty: 1, options: const {'Colour': 'Brown'});
    expect(cartStore.count.value, 3);
    expect(cartStore.lines.length, 1);
    cartStore.add(p1, qty: 1, options: const {'Colour': 'Black'});
    expect(cartStore.lines.length, 2);
    expect(cartStore.count.value, 4);

    cartStore.setQty(p5, 1);
    expect(cartStore.qtyOf(p5), 0); // no such line yet
    cartStore.add(p5);
    expect(cartStore.qtyOf(p5), 1);
    cartStore.setQty(p5, 3);
    expect(cartStore.qtyOf(p5), 3);
    cartStore.remove(p5);
    expect(cartStore.qtyOf(p5), 0);
    expect(cartStore.count.value, 4);

    cartStore.clear();
    expect(cartStore.count.value, 0);
    expect(cartStore.subtotal, 0);
  });

  testWidgets('p1 renders top bar, store link, name, price, save line',
      (tester) async {
    await pumpProduct(tester, _product('p1'));

    expect(find.text('Search Uniminute'), findsOneWidget);
    expect(find.text('Visit Velora Store'), findsOneWidget);
    expect(find.text('4.5 ★ (12)'), findsOneWidget);
    final name = tester.widget<Text>(find.text('Brown Denim Jacket'));
    expect(name.style!.fontSize, 16);
    expect(name.style!.fontWeight, FontWeight.w600);
    // Total 28px editorial serif.
    final total = tester.widget<Text>(
      find.byKey(const ValueKey('product-total')),
    );
    expect(total.data, '₹1,799');
    expect(total.style!.fontSize, 28);
    expect(total.style!.fontFamily, AppText.displayFont);
    expect(find.text('M.R.P. ₹2,199'), findsOneWidget);
    expect(find.text('18% OFF'), findsOneWidget);
    expect(find.text('You save ₹400'), findsOneWidget);
    // Options product: "From ₹X" unit line.
    expect(find.text('From ₹1,799'), findsOneWidget);
    expect(
      find.text('Availability confirmed at checkout'),
      findsOneWidget,
    );
    expect(find.text('About this product'), findsOneWidget);
    expect(
      find.text('Washed denim jacket with a boxy fit and button front.'),
      findsOneWidget,
    );
    // Discount disc on the photo.
    expect(find.text('18% off'), findsOneWidget);
    // Single seed photo: no dots / arrows.
    expect(find.byTooltip('Previous image'), findsNothing);
    expect(find.byTooltip('Next image'), findsNothing);
  });

  testWidgets('Add reads Choose colour until options are picked',
      (tester) async {
    await pumpProduct(tester, _product('p1'));

    expect(find.text('Choose colour'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('option-Colour-Brown')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('option-Colour-Brown')));
    await tester.pumpAndSettle();
    expect(find.text('Choose size'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('option-Size-M')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('option-Size-M')));
    await tester.pumpAndSettle();
    expect(find.text('Add to Cart'), findsOneWidget);
    expect(find.text('Choose colour'), findsNothing);
  });

  testWidgets('p2 size chips UK 6-10, no colour picker', (tester) async {
    await pumpProduct(tester, _product('p2'));

    expect(find.text('Choose size'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('option-Size-UK 6')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('option-Size-UK 10')),
      findsOneWidget,
    );
    expect(find.text('Colour'), findsNothing);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('option-Size-UK 8')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('option-Size-UK 8')));
    await tester.pumpAndSettle();
    expect(find.text('Add to Cart'), findsOneWidget);
  });

  testWidgets('stepper increments, unit line shows qty, bin removes',
      (tester) async {
    await pumpProduct(tester, _product('p3'));

    // No options, qty 1: no unit line yet.
    expect(find.byKey(const ValueKey('unit-line')), findsNothing);
    // At qty 1 the minus is a red bin.
    expect(find.byIcon(Icons.delete_outline), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byTooltip('Increase quantity'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);
    expect(find.text('2 × ₹2,499 each'), findsOneWidget);
    expect(find.text('₹4,998'), findsOneWidget);
    expect(find.byIcon(Icons.remove), findsOneWidget);

    // Add 2 to the cart, then back to qty 1 and tap the bin.
    await tester.tap(find.text('Add to Cart'));
    await tester.pump(const Duration(seconds: 3));
    expect(cartStore.count.value, 2);
    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    expect(cartStore.count.value, 0);
  });

  testWidgets('add to cart shows Added success state and live top-bar count',
      (tester) async {
    await pumpProduct(tester, _product('p3'));

    await tester.tap(find.text('Add to Cart'));
    await tester.pump();
    expect(find.text('Added ✓'), findsOneWidget);
    expect(cartStore.count.value, 1);
    // The 1.4s success timer: pump past it (the learned quirk —
    // pumpAndSettle alone does not advance the fake clock far
    // enough for a bare Timer), then settle the flip animation.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Added ✓'), findsNothing);
    expect(find.text('Add to Cart'), findsOneWidget);
  });

  testWidgets('heart toggles saved', (tester) async {
    // p4 is not in savedProductIds (p3/p6 are), so it starts unsaved.
    await pumpProduct(tester, _product('p4'));

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('save-heart')));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('closed store: Buy Now reads Closed today', (tester) async {
    await pumpProduct(tester, _product('p7'));

    expect(
      find.text('Store closed today · opens again tomorrow'),
      findsOneWidget,
    );
    expect(find.text('Closed today'), findsOneWidget);
    expect(find.text('Buy Now'), findsNothing);
  });

  testWidgets('reviews render stars, name, date, text; food dish empty',
      (tester) async {
    await pumpProduct(tester, _product('p1'));

    await tester.scrollUntilVisible(
      find.text('Customer reviews'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Aarav Sharma'), findsOneWidget);
    expect(find.text('· 12 Nov 2026'), findsOneWidget);
    expect(
      find.text(
        'Great fit and the washed denim looks even better in person.',
      ),
      findsOneWidget,
    );

    await pumpProduct(tester, _product('f1'));
    await tester.scrollUntilVisible(
      find.text('Customer reviews'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No reviews yet'), findsOneWidget);
    expect(
      find.text(
        'No written reviews yet. Reviews from completed orders will appear here.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('local vendors show real spec offers', (tester) async {
    await pumpProduct(tester, _product('p1'));

    await tester.scrollUntilVisible(
      find.text('Local vendors'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Compared with ₹1,799 at Velora Store'),
      findsOneWidget,
    );
    expect(find.text('Urban Threads'), findsOneWidget);
    expect(find.text('₹1,699'), findsOneWidget);
    expect(find.text('₹100 less'), findsOneWidget);

    await pumpProduct(tester, _product('p5'));
    await tester.scrollUntilVisible(
      find.text('Local vendors'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('FreshMart'), findsOneWidget);
    expect(find.text('₹66'), findsOneWidget);
    expect(find.text('₹2 less'), findsOneWidget);
    expect(find.text('Daily Basket'), findsOneWidget);
    expect(find.text('₹70'), findsOneWidget);
    expect(find.text('₹2 more'), findsOneWidget);

    // No offers: no vendors section.
    await pumpProduct(tester, _product('p4'));
    expect(find.text('Local vendors'), findsNothing);
  });

  testWidgets('search field opens Search; Compare opens Compare placeholder',
      (tester) async {
    await pumpProduct(tester, _product('p1'));

    await tester.tap(find.text('Search Uniminute'));
    await tester.pumpAndSettle();
    // Real SearchScreen (screen 5) — hint board heading, not a placeholder.
    expect(find.text('Shop by department'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Local vendors'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Compare all'));
    await tester.pumpAndSettle();
    expect(find.text('Compare arrives in the next push'), findsOneWidget);
  });

  testWidgets('Visit store opens the Store detail screen', (tester) async {
    await pumpProduct(tester, _product('p1'));

    await tester.tap(find.text('Visit Velora Store'));
    await tester.pumpAndSettle();
    expect(find.text('Trendy fashion, up to 40% off'), findsOneWidget);
    expect(find.byKey(const ValueKey('store-menu-heading')), findsOneWidget);
  });

  testWidgets('Buy Now adds and goes to Cart placeholder', (tester) async {
    await pumpProduct(tester, _product('p3'));

    await tester.tap(find.text('Buy Now'));
    await tester.pumpAndSettle();
    expect(cartStore.count.value, 1);
    expect(find.text('Cart arrives in the next push'), findsOneWidget);
  });

  testWidgets('out of stock shows the availability line', (tester) async {
    await pumpProduct(
      tester,
      const Product(
        id: 'p9',
        name: 'Sold Out Thing',
        category: 'Audio',
        tab: 'Electronics',
        price: 100,
        store: 'GadgetHub',
        description: 'Gone.',
        stockNote: 'Out of stock',
      ),
    );

    expect(find.text('Currently out of stock'), findsOneWidget);
  });

  testWidgets('Only N left shows the "<N> available" line',
      (tester) async {
    await pumpProduct(
      tester,
      const Product(
        id: 'p10',
        name: 'Nearly Gone Thing',
        category: 'Audio',
        tab: 'Electronics',
        price: 100,
        store: 'GadgetHub',
        description: 'Almost gone.',
        stockNote: 'Only 3 left',
      ),
    );

    expect(find.text('3 available'), findsOneWidget);
  });

  testWidgets('Product golden at 390x844', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: uniminuteTheme(),
        home: ProductDetailScreen(
          product: _product('p1'),
          heroTag: 'test-hero',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(ProductDetailScreen),
      matchesGoldenFile('goldens/product_390x844.png'),
    );
  });
}
