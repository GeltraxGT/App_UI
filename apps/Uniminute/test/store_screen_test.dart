import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniminute/data/mock_data.dart';
import 'package:uniminute/main.dart';
import 'package:uniminute/screens/store_screen.dart';
import 'package:uniminute/screens/stores_screen.dart';
import 'package:uniminute/theme.dart';

Shop _shop(String name) => shops.firstWhere((s) => s.name == name);

/// Phone-sized test viewport (390x844 logical, 2x DPR).
Future<void> pumpStore(WidgetTester tester, Shop shop) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: uniminuteTheme(),
      home: StoreScreen(shop: shop),
    ),
  );
  await tester.pumpAndSettle();
}

/// Home, for the navigation tests (same viewport as home_screen_test).
Future<void> pumpHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(const UniminuteApp());
  await tester.pumpAndSettle();
}

/// Stores list, for the navigation test.
Future<void> pumpStores(WidgetTester tester) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: uniminuteTheme(),
      home: StoresScreen(onOpenTab: (_) {}),
    ),
  );
  await tester.pumpAndSettle();
}

String _menuCount(WidgetTester tester) =>
    tester
        .widget<Text>(find.byKey(const ValueKey('store-menu-count')))
        .data!;

void main() {
  test('real menus are transcribed verbatim from seed_food.go', () {
    expect(pureBitesMenu.length, 15);
    expect(
      pureBitesMenu.fold(0, (n, s) => n + s.items.length),
      107,
    );
    expect(khanaKhajanaMenu.length, 14);
    expect(
      khanaKhajanaMenu.fold(0, (n, s) => n + s.items.length),
      118,
    );
    expect(totalMenuDishes, 225);
    // Spot-check names, sections and prices against the seed.
    expect(pureBitesMenu.first.name, 'Thalis');
    expect(pureBitesMenu.first.items.first.name, 'PB Special Thali');
    expect(pureBitesMenu.first.items.first.price, 129);
    expect(khanaKhajanaMenu.first.name, "Mehar's Special");
    expect(khanaKhajanaMenu.first.items.first.name, 'Bun Samosa');
    expect(khanaKhajanaMenu.first.items.first.price, 50);
  });

  testWidgets('Pure Bites renders cover, name, tagline, chips, Menu heading',
      (tester) async {
    await pumpStore(tester, _shop('Pure Bites'));

    final name = tester.widget<Text>(find.text('Pure Bites').first);
    expect(name.style!.fontSize, 38);
    expect(find.text('Bite into happiness'), findsOneWidget);
    expect(find.text('Local delivery'), findsOneWidget);
    expect(find.text('Online or cash'), findsOneWidget);
    expect(find.byKey(const ValueKey('store-menu-heading')), findsOneWidget);
    expect(_menuCount(tester), '(107)');
    // First section + first dish are on screen. (The section heading
    // renders name and count as separate texts; two sections have
    // 4 items — Thalis and Biryani.)
    expect(find.text('Thalis'), findsOneWidget);
    expect(find.text('(4)'), findsNWidgets(2));
    expect(find.text('Closed today. Browse the menu and come back tomorrow to order.'), findsNothing);
  });

  testWidgets('closed store shows the amber banner + Products heading',
      (tester) async {
    await pumpStore(tester, _shop('Wrap & Give'));

    expect(
      find.text('Closed today. Browse the menu and come back tomorrow to order.'),
      findsOneWidget,
    );
    expect(find.text('Products'), findsOneWidget);
    expect(_menuCount(tester), '(1)');
    expect(find.text('Hampers'), findsOneWidget);
    expect(find.text('Premium Gift Hamper'), findsOneWidget);
  });

  testWidgets('store with no products shows the empty state, no search',
      (tester) async {
    await pumpStore(tester, _shop('FreshMart'));

    expect(find.text('No products listed yet'), findsOneWidget);
    expect(find.byKey(const ValueKey('store-search')), findsNothing);
    expect(find.widgetWithText(ElevatedButton, 'Menu'), findsNothing);
  });

  testWidgets('in-shop search filters live; no match shows the empty state',
      (tester) async {
    await pumpStore(tester, _shop('Pure Bites'));

    await tester.enterText(
      find.byKey(const ValueKey('store-search')),
      'thali',
    );
    await tester.pumpAndSettle();
    expect(_menuCount(tester), '(4)');
    expect(find.text('Thalis'), findsOneWidget);
    expect(find.text('Biryani'), findsNothing);
    expect(find.text('No matching items'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('store-search')),
      'paneer',
    );
    await tester.pumpAndSettle();
    // Paneer Combo + Paneer Parantha + 10 Main Course + Paneer
    // Biryani + Paneer Tikki Burger + Paneer Makhani Sandwich +
    // Paneer Wrap + Paneer Loaded Fries.
    expect(_menuCount(tester), '(17)');
    expect(find.text('Main Course'), findsOneWidget);
    expect(find.text('Thalis'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('store-search')),
      'zzzqqq',
    );
    await tester.pumpAndSettle();
    expect(find.text('No matching items'), findsOneWidget);
    expect(
      find.text(
        'Try a different item name or clear your search to browse this shop.',
      ),
      findsOneWidget,
    );

    // The empty state is below the fold — scroll it into view
    // before tapping (the tap would otherwise miss off-screen).
    await tester.scrollUntilVisible(
      find.text('Clear search'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();
    expect(_menuCount(tester), '(107)');
    expect(find.text('Thalis'), findsOneWidget);
  });

  testWidgets('Menu sheet categories filter to one section', (tester) async {
    await pumpStore(tester, _shop('Pure Bites'));

    // The phone has no inline category row (web nav is `hidden
    // lg:flex`) — categories live only in the Menu sheet.
    expect(find.byKey(const ValueKey('store-category-row')), findsNothing);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Menu'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('menu-category-Biryani')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('menu-category-Biryani')));
    await tester.pumpAndSettle();
    expect(_menuCount(tester), '(4)');
    expect(find.text('Biryani'), findsOneWidget);
    expect(find.text('Thalis'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Paneer Biryani'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Paneer Biryani'), findsOneWidget);

    // Reopen the sheet and pick "All items" to clear the filter.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-category-all')));
    await tester.pumpAndSettle();
    expect(_menuCount(tester), '(107)');
    expect(find.text('Thalis'), findsOneWidget);
  });

  testWidgets('search X clears the query but keeps the category',
      (tester) async {
    await pumpStore(tester, _shop('Pure Bites'));

    // Pick Biryani in the Menu sheet, then search within it.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-category-Biryani')));
    await tester.pumpAndSettle();
    expect(_menuCount(tester), '(4)');

    await tester.enterText(
      find.byKey(const ValueKey('store-search')),
      'paneer',
    );
    await tester.pumpAndSettle();
    expect(_menuCount(tester), '(1)');
    expect(find.text('Paneer Biryani'), findsOneWidget);

    // The X clears the query; the Biryani filter stays.
    await tester.tap(find.byTooltip('Clear shop search'));
    await tester.pumpAndSettle();
    expect(_menuCount(tester), '(4)');
    expect(find.text('Biryani'), findsOneWidget);
    expect(find.text('Thalis'), findsNothing);
  });

  testWidgets('searching "food" does not match every item', (tester) async {
    await pumpStore(tester, _shop('Pure Bites'));

    await tester.enterText(
      find.byKey(const ValueKey('store-search')),
      'food',
    );
    await tester.pumpAndSettle();
    // No dish name, category or section contains "food" — before
    // the fix, a literal ' Food' was appended to every product and
    // this matched all 107.
    expect(_menuCount(tester), '(0)');
    expect(find.text('No matching items'), findsOneWidget);
  });

  testWidgets('floating Menu button opens the sheet; picking filters',
      (tester) async {
    await pumpStore(tester, _shop('Pure Bites'));

    await tester.tap(find.widgetWithText(ElevatedButton, 'Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Close'), findsOneWidget);
    expect(find.byKey(const ValueKey('menu-category-Biryani')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('menu-category-Biryani')));
    await tester.pumpAndSettle();
    // The sheet closed and the Biryani filter applied.
    expect(find.text('Close'), findsNothing);
    expect(_menuCount(tester), '(4)');
    expect(find.text('Biryani'), findsOneWidget);
    expect(find.text('Thalis'), findsNothing);
  });

  testWidgets('back button pops back to Home', (tester) async {
    await pumpHome(tester);

    await tester.scrollUntilVisible(
      find.text('Stores near you'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // The store rail is a lazy horizontal list — drag it left so the
    // 7th card (Pure Bites) is built before tapping it.
    await tester.drag(
      find.byKey(const ValueKey('store-rail')),
      const Offset(-2000, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pure Bites').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('store-menu-heading')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('Choose delivery location'), findsOneWidget);
    expect(find.text('Menu'), findsNothing);
  });

  testWidgets('Stores list row opens the Store detail screen',
      (tester) async {
    await pumpStores(tester);

    await tester.scrollUntilVisible(
      find.text('Pure Bites').first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Pure Bites').first);
    await tester.pumpAndSettle();
    expect(find.text('Bite into happiness'), findsOneWidget);
    expect(find.byKey(const ValueKey('store-menu-heading')), findsOneWidget);
    expect(_menuCount(tester), '(107)');
  });

  testWidgets('Home store card opens the Store detail screen',
      (tester) async {
    await pumpHome(tester);

    await tester.scrollUntilVisible(
      find.text('Stores near you'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    // The store rail is a lazy horizontal list — drag it left so the
    // 8th card (Khana Khajana) is built before tapping it.
    await tester.drag(
      find.byKey(const ValueKey('store-rail')),
      const Offset(-2000, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Khana Khajana').first);
    await tester.pumpAndSettle();
    expect(find.text('Chaat, chinese and tandoor'), findsOneWidget);
    expect(find.byKey(const ValueKey('store-menu-heading')), findsOneWidget);
    expect(_menuCount(tester), '(118)');
  });

  testWidgets('Store golden at 390x844', (tester) async {
    tester.view.physicalSize = const Size(780, 1688);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: uniminuteTheme(),
        home: StoreScreen(shop: _shop('Pure Bites')),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(StoreScreen),
      matchesGoldenFile('goldens/store_390x844.png'),
    );
  });
}
