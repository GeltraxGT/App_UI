import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniminute/data/mock_data.dart';
import 'package:uniminute/main.dart';
import 'package:uniminute/screens/stores_screen.dart';
import 'package:uniminute/theme.dart';

/// Phone-sized test viewport (390x844 logical, 2x DPR). [tall] uses a
/// 1400px-tall viewport so the lazy ListView builds every row at once.
Future<void> pumpStores(WidgetTester tester,
    {String? tab, bool tall = false}) async {
  tester.view.physicalSize =
      tall ? const Size(780, 2800) : const Size(780, 1688);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: uniminuteTheme(),
      home: StoresScreen(tab: tab, onOpenTab: (_) {}),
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

void main() {
  testWidgets('header + all 8 stores render in seed order', (tester) async {
    // Tall viewport so the lazy ListView builds every row at once.
    tester.view.physicalSize = const Size(780, 2800);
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

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('screen-header-title')))
          .data,
      'Stores near you',
    );
    final names = shops.map((s) => s.name).toSet();
    final rendered = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where(names.contains)
        .toList();
    expect(rendered, shops.map((s) => s.name).toList());
  });

  testWidgets('closed store shows the closed line, open stores show 12 mins', (
    tester,
  ) async {
    // Tall viewport: the lazy ListView only builds the last row when
    // it fits on screen.
    await pumpStores(tester, tall: true);

    expect(find.text('Closed today · back tomorrow'), findsOneWidget);
    // 7 of the 8 shops are open.
    expect(find.text(deliveryEta), findsNWidgets(7));
    // The closed store is Wrap & Give (spec §5).
    expect(find.text('Wrap & Give'), findsOneWidget);
  });

  testWidgets('department filter narrows the list + changes the header', (
    tester,
  ) async {
    await pumpStores(tester, tab: 'Food');

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('screen-header-title')))
          .data,
      'Food stores',
    );
    for (final name in ['Spice Kitchen', 'Pure Bites', 'Khana Khajana']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Velora Store'), findsNothing);
    expect(find.text('GadgetHub'), findsNothing);
  });

  testWidgets('empty filter shows the empty state', (tester) async {
    await pumpStores(tester, tab: 'Stationery');

    expect(find.text('No stores in this category yet.'), findsOneWidget);
    for (final shop in shops) {
      expect(find.text(shop.name), findsNothing);
    }
  });

  testWidgets(
    'tapping a Home store card opens the Store detail screen (push 3)',
    (tester) async {
      await pumpHome(tester);

      await tester.scrollUntilVisible(
        find.text('Stores near you'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.scrollUntilVisible(
        find.text('Velora Store').first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Velora Store').first);
      await tester.pumpAndSettle();

      // The web links store cards to /store/{name} — the Store screen
      // shows the 38px serif store name and the "Products" heading.
      expect(find.text('Velora Store'), findsWidgets);
      expect(find.text('Products'), findsOneWidget);
      expect(find.text('Choose delivery location'), findsNothing);
    },
  );

  testWidgets('"See all" opens the Stores list scoped to the tab', (
    tester,
  ) async {
    await pumpHome(tester);

    // Pick the Food tab, then open the list from its See all link.
    await tester.tap(find.text('Food').first);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Stores near you'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('stores-see-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stores-see-all')));
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('screen-header-title')))
          .data,
      'Food stores',
    );
    expect(find.text('Spice Kitchen'), findsOneWidget);
    expect(find.text('Velora Store'), findsNothing);
  });

  testWidgets('back button pops back to Home', (tester) async {
    await pumpHome(tester);

    await tester.scrollUntilVisible(
      find.text('Stores near you'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.byKey(const ValueKey('stores-see-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('stores-see-all')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('screen-header-title')), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('screen-header-title')), findsNothing);
    expect(find.text('Choose delivery location'), findsOneWidget);
  });

  testWidgets('Stores golden at 390x844', (tester) async {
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
    await expectLater(
      find.byType(StoresScreen),
      matchesGoldenFile('goldens/stores_390x844.png'),
    );
  });
}
