import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniminute/main.dart';
import 'package:uniminute/screens/home_screen.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR).
Future<void> pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const UniminuteApp());
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('service header shows wordmark + delivery location',
      (tester) async {
    await pumpHome(tester);

    expect(find.text('Uniminute'), findsWidgets);
    expect(find.text('Choose delivery location'), findsOneWidget);
  });

  testWidgets('search launch pill renders', (tester) async {
    await pumpHome(tester);

    expect(
      find.text('Search products, shops and more'),
      findsOneWidget,
    );
  });

  testWidgets('department strip shows All first, then the seed tabs',
      (tester) async {
    await pumpHome(tester);

    for (final dept in ['All', 'Food', 'Grocery', 'Electronics']) {
      expect(find.text(dept), findsWidgets);
    }
    // The last tiles start off-screen to the right; drag the strip.
    await tester.drag(find.text('All'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Gifts'), findsWidgets);
    expect(find.text('Beauty'), findsWidgets);
  });

  testWidgets('campaign deck shows the invented Forest/Lime banner first',
      (tester) async {
    await pumpHome(tester);

    expect(find.text('THE LOCAL EDIT'), findsOneWidget);
    expect(find.text('A little delight, close by.'), findsOneWidget);
    expect(find.text('Explore the edit'), findsOneWidget);
  });

  testWidgets('Around you shelf lists discounted products', (tester) async {
    await pumpHome(tester);

    expect(find.text('Around you'), findsOneWidget);
    expect(find.text('Fresh picks with a real saving'), findsOneWidget);
    // p1, p3, p5, p7 carry an INVENTED MRP, so they show a discount.
    // The same product renders in several rails + the grid, so scroll
    // to the first match.
    await tester.scrollUntilVisible(
      find.text('Brown Denim Jacket').first,
      200,
      scrollable: find.byType(Scrollable).first);
    expect(find.text('Brown Denim Jacket'), findsWidgets);
  });

  testWidgets('per-department category sections render tile grids',
      (tester) async {
    await pumpHome(tester);

    // The Food section's first tile is the Biryani category.
    await tester.scrollUntilVisible(find.text('Biryani'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Biryani'), findsOneWidget);
    expect(find.text('Food'), findsWidgets);
    expect(find.text('See all'), findsWidgets);
  });

  testWidgets('Stores near you rail lists the seed shops', (tester) async {
    await pumpHome(tester);

    await tester.scrollUntilVisible(find.text('Stores near you'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Stores near you'), findsOneWidget);
    expect(find.text('Local storefronts, one tap away'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Velora Store').first, 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Velora Store'), findsWidgets);
    // The closed store sits off-screen to the right inside the rail;
    // drag the rail itself left to reveal it. Make sure the rail is
    // on-screen first: the Velora scroll above can leave it below the
    // fold, and an off-screen drag misses.
    await tester.ensureVisible(find.byKey(const ValueKey('store-rail')));
    await tester.pumpAndSettle();
    await tester.dragFrom(
      tester.getCenter(find.byKey(const ValueKey('store-rail'))),
      const Offset(-1200, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Wrap & Give'), findsWidgets);
    expect(find.text('Closed today · back tomorrow'), findsWidgets);
  });

  testWidgets('Saved for later shelf lists the saved products',
      (tester) async {
    await pumpHome(tester);

    await tester.scrollUntilVisible(find.text('Saved for later'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Saved for later'), findsOneWidget);
    expect(find.text('Your shortlist is waiting'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Wireless Headphones').first,
      200,
      scrollable: find.byType(Scrollable).first);
    expect(find.text('Wireless Headphones'), findsWidgets);
  });

  testWidgets('Discover grid shows 12 first, Show more reveals the rest',
      (tester) async {
    await pumpHome(tester);

    await tester.scrollUntilVisible(
      find.text('Discover local favourites'),
      300,
      scrollable: find.byType(Scrollable).first);
    expect(find.text('Discover local favourites'), findsOneWidget);
    // 14 mock products: 12 shown, "Show 2 more" reveals the last 2.
    await tester.ensureVisible(find.text('Show 2 more'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show 2 more'));
    await tester.pumpAndSettle();
    expect(find.text('Show 2 more'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Pani Wale Gol Gappe').first,
      300,
      scrollable: find.byType(Scrollable).first);
    expect(find.text('Pani Wale Gol Gappe'), findsWidgets);
  });

  testWidgets('department tap switches the Discover heading + grid',
      (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Food').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Explore Food'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Explore Food'), findsOneWidget);
    // Category sections only exist on the All tab.
    expect(find.text('Biryani'), findsNothing);
  });

  testWidgets('department tap re-scopes shelves and stores',
      (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Food').first);
    await tester.pumpAndSettle();
    // No discounted food products, so the Around you shelf is hidden.
    expect(find.text('Around you'), findsNothing);
    // Saved for later keeps the saved food product (Veg Biryani, p6).
    expect(find.text('Saved for later'), findsOneWidget);
    // The Stores rail keeps only the food shops.
    await tester.scrollUntilVisible(find.text('Stores near you'), 300,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Velora Store'), findsNothing);
    await tester.scrollUntilVisible(find.text('Spice Kitchen').first, 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('Spice Kitchen'), findsWidgets);
  });

  testWidgets('search placeholder cycles department headlines',
      (tester) async {
    await pumpHome(tester);

    expect(find.text('Search products, shops and more'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pump();
    expect(find.text('Search products, shops and more'), findsNothing);
    // The first department headline is also the first campaign title,
    // so it shows in two places.
    expect(find.text('A little delight, close by.'), findsWidgets);
  });

  testWidgets('campaign deck auto-advances after 6s', (tester) async {
    await pumpHome(tester);

    // PageView builds lazily, so the second banner is not in the tree
    // until the deck advances to it.
    expect(find.text('FRESH PICKS'), findsNothing);
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
    expect(find.text('FRESH PICKS'), findsOneWidget);
  });

  testWidgets('closing panel scrolls back to top', (tester) async {
    await pumpHome(tester);

    await tester.scrollUntilVisible(
      find.text('Local stores.\nGood things, close by.'),
      300,
      scrollable: find.byType(Scrollable).first);
    expect(
      find.text('Local stores.\nGood things, close by.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('back-to-top')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('back-to-top')));
    await tester.pumpAndSettle();
    expect(find.text('Choose delivery location'), findsOneWidget);
  });

  testWidgets('bottom nav is present; Cart opens the coming-soon screen',
      (tester) async {
    await pumpHome(tester);

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Cart'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(find.text('Cart arrives in the next push'), findsOneWidget);
  });

  testWidgets('quick-add bumps the cart badge', (tester) async {
    await pumpHome(tester);

    // p5 Fresh Milk has no options, so it has a quick-add disc.
    await tester.scrollUntilVisible(find.text('Fresh Milk 1L').first, 200, scrollable: find.byType(Scrollable).first);
    final addButtons = find.byIcon(Icons.add);
    expect(addButtons, findsWidgets);
    await tester.ensureVisible(addButtons.first);
    await tester.pumpAndSettle();
    await tester.tap(addButtons.first);
    await tester.pumpAndSettle();
    expect(find.text('1'), findsWidgets);
  });

  testWidgets('Home golden at 390x844', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const UniminuteApp());
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(HomeScreen),
      matchesGoldenFile('goldens/home_390x844.png'),
    );
  });
}
