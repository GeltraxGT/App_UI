import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniminute/screens/collection_screen.dart';
import 'package:uniminute/screens/product_screen.dart';
import 'package:uniminute/theme.dart';
import 'package:uniminute/widgets/product_card.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR).
Future<void> pumpCollection(
  WidgetTester tester, {
  String? tab,
  String? category,
}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: uniminuteTheme(),
      home: CollectionScreen(tab: tab, category: category),
    ),
  );
  await tester.pumpAndSettle();
}

String _count(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('collection-count'))).data!;

List<String> _visibleNames(WidgetTester tester) => tester
    .widgetList<ProductCard>(find.byType(ProductCard))
    .map((c) => c.product.name)
    .toList();

Future<void> _pickSort(WidgetTester tester, String label) async {
  await tester.tap(find.byKey(const ValueKey('collection-sort-button')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('All scope shows 12 of 14 with count + Show more',
      (tester) async {
    await pumpCollection(tester);

    expect(find.text('Shop'), findsOneWidget);
    expect(_count(tester), '14 products');
    expect(_visibleNames(tester).length, 12);
    expect(_visibleNames(tester).first, 'Brown Denim Jacket');
    expect(find.text('Show 2 more'), findsOneWidget);

    // The button is below the fold — scroll it into view before
    // tapping (the tap would otherwise miss off-screen).
    await tester.scrollUntilVisible(
      find.text('Show 2 more'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Show 2 more'));
    await tester.pumpAndSettle();
    expect(_visibleNames(tester).length, 14);
    expect(find.text('Show 2 more'), findsNothing);
    expect(_count(tester), '14 products');
  });

  testWidgets('tab scope filters by product.tab', (tester) async {
    await pumpCollection(tester, tab: 'Food');

    expect(find.text('Food'), findsOneWidget);
    expect(_count(tester), '7 products');
    expect(find.text('Show 2 more'), findsNothing);
    // The Food scope is the catalogue biryani + the six dishes.
    expect(_visibleNames(tester), contains('Veg Biryani'));
    expect(_visibleNames(tester), contains('Bun Samosa'));
    expect(_visibleNames(tester), isNot(contains('Fresh Milk 1L')));
  });

  testWidgets('sort dropdown lists all four options', (tester) async {
    await pumpCollection(tester);

    await tester.tap(find.byKey(const ValueKey('collection-sort-button')));
    await tester.pumpAndSettle();
    expect(find.text('Relevance'), findsWidgets);
    expect(find.text('Price: low to high'), findsOneWidget);
    expect(find.text('Price: high to low'), findsOneWidget);
    expect(find.text('Name A–Z'), findsOneWidget);
  });

  testWidgets('sort Price: low to high puts the cheapest first',
      (tester) async {
    await pumpCollection(tester);

    await _pickSort(tester, 'Price: low to high');
    expect(_visibleNames(tester).first, 'Bun Samosa');
    expect(_count(tester), '14 products');
    expect(find.text('Price: low to high'), findsOneWidget);
  });

  testWidgets('sort Price: high to low puts the Smart Watch first',
      (tester) async {
    await pumpCollection(tester);

    await _pickSort(tester, 'Price: high to low');
    expect(_visibleNames(tester).first, 'Smart Watch');
  });

  testWidgets('sort Name A–Z puts Aloo Tikki Burger first',
      (tester) async {
    await pumpCollection(tester);

    await _pickSort(tester, 'Name A–Z');
    expect(_visibleNames(tester).first, 'Aloo Tikki Burger');
  });

  testWidgets('Filter sheet applies the category on Apply',
      (tester) async {
    await pumpCollection(tester);

    await tester.tap(find.byKey(const ValueKey('collection-filter-button')));
    await tester.pumpAndSettle();
    // "Filter" appears twice now: the toolbar button + the sheet
    // heading.
    expect(find.text('Filter'), findsNWidgets(2));
    expect(find.text('Category'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('filter-category-Biryani')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('filter-category-Biryani')));
    await tester.pumpAndSettle();
    // The category list is taller than the sheet's 80vh, so Apply
    // sits below the fold inside the sheet's scroll view.
    await tester.ensureVisible(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(_count(tester), '2 products');
    expect(_visibleNames(tester), everyElement('Veg Biryani'));
    // The sheet is gone — only the toolbar Filter button remains.
    expect(find.text('Filter'), findsOneWidget);
  });

  testWidgets('dismissing the Filter sheet discards the selection',
      (tester) async {
    await pumpCollection(tester);

    await tester.tap(find.byKey(const ValueKey('collection-filter-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('filter-category-Biryani')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Close filters'));
    await tester.pumpAndSettle();

    expect(_count(tester), '14 products');
    expect(_visibleNames(tester).first, 'Brown Denim Jacket');
  });

  testWidgets('filtered empty shows the verbatim copy + Browse all clears',
      (tester) async {
    await pumpCollection(tester, tab: 'Food', category: 'Audio');

    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(
      find.text(
        'No products match your filters. Try a different category or search.',
      ),
      findsOneWidget,
    );
    expect(find.text('Browse all'), findsOneWidget);
    expect(find.byKey(const ValueKey('collection-count')), findsNothing);

    await tester.tap(find.text('Browse all'));
    await tester.pumpAndSettle();
    // Browse all goes to unscoped /shop: all 14 products, not just
    // the 7 in the Food scope.
    expect(_count(tester), '14 products');
    expect(find.text('Nothing here yet'), findsNothing);
  });

  testWidgets('scoped empty shows the verbatim copy; Browse all resets',
      (tester) async {
    await pumpCollection(tester, tab: 'Stationery');

    expect(find.text('Nothing in Stationery yet'), findsOneWidget);
    expect(
      find.text('Check back soon — new items are added regularly.'),
      findsOneWidget,
    );
    expect(find.text('Browse all'), findsOneWidget);

    await tester.tap(find.text('Browse all'));
    await tester.pumpAndSettle();
    expect(find.text('Shop'), findsOneWidget);
    expect(_count(tester), '14 products');
  });

  testWidgets('tapping a card opens the product detail screen',
      (tester) async {
    await pumpCollection(tester);

    await tester.tap(find.text('Brown Denim Jacket'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);
  });

  testWidgets('Collection golden at 390x844', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: uniminuteTheme(),
        home: const CollectionScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(CollectionScreen),
      matchesGoldenFile('goldens/collection_390x844.png'),
    );
  });
}
