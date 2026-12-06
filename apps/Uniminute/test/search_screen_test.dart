import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniminute/screens/product_screen.dart';
import 'package:uniminute/screens/search_screen.dart';
import 'package:uniminute/theme.dart';
import 'package:uniminute/widgets/product_card.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR).
Future<void> pumpSearch(
  WidgetTester tester, {
  String? initialQuery,
  String? tab,
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: uniminuteTheme(),
      home: SearchScreen(initialQuery: initialQuery, tab: tab),
    ),
  );
  await tester.pumpAndSettle();
}

/// Types [query] and waits out the 250ms debounce + 250ms mock delay.
/// (pumpAndSettle alone does not advance the fake clock far enough
/// for the bare timers — pump the durations first.)
Future<void> searchFor(WidgetTester tester, String query) async {
  await tester.enterText(
    find.byKey(const ValueKey('search-field')),
    query,
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hint board shows departments, categories, popular picks',
      (tester) async {
    await pumpSearch(tester);

    expect(find.text('Search products, shops'), findsOneWidget);
    expect(find.text('Shop by department'), findsOneWidget);
    expect(find.text('Shop by category'), findsOneWidget);
    // p3 (Wireless Headphones) is discounted, so the web rule gives
    // the "On offer right now" heading for the picks.
    expect(find.text('On offer right now'), findsOneWidget);
    // Picks are p3, p6, p1 (INVENTED pick, spec §5).
    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('Veg Biryani'), findsOneWidget);
    expect(find.text('Brown Denim Jacket'), findsOneWidget);
    // Department rows (All is not a department row).
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Grocery'), findsOneWidget);
    expect(find.text('Electronics'), findsOneWidget);
    // Category faces are 78px circular faces (the first few are
    // on-screen in the horizontal rail; later ones are lazy-built).
    expect(
      find.byKey(const ValueKey('search-face-Audio')),
      findsOneWidget,
    );
  });

  testWidgets('typing shows a skeleton, then live results with a count',
      (tester) async {
    await pumpSearch(tester);

    await tester.enterText(
      find.byKey(const ValueKey('search-field')),
      'biryani',
    );
    // Debounce (250ms) fired — the mock delay is still running, so
    // the skeleton shimmer is on screen.
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('search-skeleton')), findsOneWidget);
    expect(find.text('Shop by department'), findsNothing);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('search-skeleton')), findsNothing);
    expect(find.text('2 results for "biryani"'), findsOneWidget);
    // Both the catalogue Veg Biryani (Spice Kitchen) and the Pure
    // Bites dish match by name and category.
    expect(find.text('Veg Biryani'), findsNWidgets(2));
    expect(find.text('Best match'), findsOneWidget);
  });

  testWidgets('search matches name, store and category, case-insensitive',
      (tester) async {
    await pumpSearch(tester);

    // Store match: GadgetHub sells the headphones.
    await searchFor(tester, 'GADGETHUB');
    expect(find.text('1 result for "GADGETHUB"'), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsOneWidget);

    // Category match: Audio.
    await searchFor(tester, 'audio');
    expect(find.text('1 result for "audio"'), findsOneWidget);
    expect(find.text('Wireless Headphones'), findsOneWidget);
  });

  testWidgets('sort dropdown reorders by price and discount',
      (tester) async {
    await pumpSearch(tester);

    // 'e' matches every product (name, store or category).
    await searchFor(tester, 'e');
    expect(find.text('14 results for "e"'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('search-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: low to high').last);
    await tester.pumpAndSettle();
    expect(find.text('Price: low to high'), findsOneWidget);
    final cheapestFirst = tester
        .widgetList<ProductCard>(find.byType(ProductCard))
        .first
        .product;
    expect(cheapestFirst.price, 50);

    await tester.tap(find.byKey(const ValueKey('search-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Price: high to low').last);
    await tester.pumpAndSettle();
    final priciestFirst = tester
        .widgetList<ProductCard>(find.byType(ProductCard))
        .first
        .product;
    expect(priciestFirst.price, 4499);

    await tester.tap(find.byKey(const ValueKey('search-sort')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Biggest discount').last);
    await tester.pumpAndSettle();
    final biggestDiscountFirst = tester
        .widgetList<ProductCard>(find.byType(ProductCard))
        .first
        .product;
    // p8 is 20% off (₹599 of ₹749) — the biggest discount in the
    // catalogue (p7 19%, p1 18%, p3 17%, p5 14%).
    expect(biggestDiscountFirst.id, 'p8');
  });

  testWidgets('no results shows the empty state; Browse all clears',
      (tester) async {
    await pumpSearch(tester);

    await searchFor(tester, 'zzzqqq');
    expect(find.text('No products found'), findsOneWidget);
    expect(
      find.text('Try a different name or browse all departments.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Browse all products'));
    await tester.pumpAndSettle();
    expect(find.text('No products found'), findsNothing);
    expect(find.text('Shop by department'), findsOneWidget);
    expect(find.text('Shop by category'), findsOneWidget);
  });

  testWidgets('clear X empties the field and restores the hint board',
      (tester) async {
    await pumpSearch(tester);

    await searchFor(tester, 'milk');
    expect(find.text('1 result for "milk"'), findsOneWidget);
    expect(find.text('Fresh Milk 1L'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Shop by department'), findsOneWidget);
    expect(find.text('Fresh Milk 1L'), findsNothing);
  });

  testWidgets('tab scope shows the chip and limits results',
      (tester) async {
    await pumpSearch(tester, tab: 'Food');

    expect(find.text('Search in Food'), findsOneWidget);
    expect(find.byKey(const ValueKey('search-scope-chip')), findsOneWidget);
    expect(find.text('In Food'), findsOneWidget);
    // No department section when scoped; faces are "Browse <tab>".
    expect(find.text('Shop by department'), findsNothing);
    expect(find.text('Browse Food'), findsOneWidget);

    // Milk is Grocery, not Food — no results inside the scope.
    await searchFor(tester, 'milk');
    expect(find.text('No products found'), findsOneWidget);

    // Dropping the scope re-runs the same query across the full
    // catalogue — the results stay, the chip goes.
    await tester.tap(find.byKey(const ValueKey('search-scope-chip')));
    await tester.pumpAndSettle();
    expect(find.text('In Food'), findsNothing);
    expect(find.text('1 result for "milk"'), findsOneWidget);

    // Clearing the query then restores the unscoped hint board.
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Shop by department'), findsOneWidget);
  });

  testWidgets('tapping a department row scopes to that department',
      (tester) async {
    await pumpSearch(tester);

    await tester.tap(find.byKey(const ValueKey('search-department-Food')));
    await tester.pumpAndSettle();
    expect(find.text('In Food'), findsOneWidget);
    expect(find.text('Browse Food'), findsOneWidget);
    expect(find.text('Shop by department'), findsNothing);
  });

  testWidgets('tapping a category face searches that category',
      (tester) async {
    await pumpSearch(tester);

    // The Biryani face is off-screen in the horizontal rail — drag
    // the rail left so it is built before tapping it.
    await tester.drag(
      find.byKey(const ValueKey('search-face-rail')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('search-face-Biryani')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('2 results for "Biryani"'), findsOneWidget);
    expect(find.text('Veg Biryani'), findsNWidgets(2));
  });

  testWidgets('initialQuery runs the search on open', (tester) async {
    await pumpSearch(tester, initialQuery: 'milk');

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('1 result for "milk"'), findsOneWidget);
    expect(find.text('Fresh Milk 1L'), findsOneWidget);
  });

  testWidgets('tapping a result opens the product detail screen',
      (tester) async {
    await pumpSearch(tester);

    await searchFor(tester, 'headphones');
    expect(find.text('Wireless Headphones'), findsOneWidget);

    await tester.tap(find.text('Wireless Headphones'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    final detail = tester.widget<ProductDetailScreen>(
      find.byType(ProductDetailScreen),
    );
    expect(detail.product.id, 'p3');
    expect(detail.heroTag, 'search-p3');
  });

  testWidgets('back button pops', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: uniminuteTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SearchScreen(),
                    ),
                  );
                },
                child: const Text('Open search'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open search'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsNothing);
    expect(find.text('Open search'), findsOneWidget);
  });

  testWidgets('Search golden at 390x844', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: uniminuteTheme(),
        home: const SearchScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SearchScreen),
      matchesGoldenFile('goldens/search_390x844.png'),
    );
  });
}
