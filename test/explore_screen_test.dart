import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/features/explore/screens/explore_screen.dart';
import 'package:tipido/features/explore/services/recent_searches_store.dart';

void main() {
  setUp(() {
    RecentSearchesStore.instance.clear();
  });

  testWidgets('explore screen displays all 7 categories and browses by category',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const TipidoApp(initialRoute: AppRoutes.explore),
    );

    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);

    final mainScrollable = find.byType(Scrollable).first;
    const expectedCategories = [
      'Groceries',
      'Beverages',
      'Personal Care',
      'Household Essentials',
      'School Supplies',
      'Food and Snacks',
      'Cleaning Supplies',
    ];

    for (final name in expectedCategories) {
      await tester.scrollUntilVisible(
        find.text(name).first,
        200,
        scrollable: mainScrollable,
      );
      expect(find.text(name), findsWidgets);
    }

    await tester.scrollUntilVisible(
      find.text('Beverages').first,
      -200,
      scrollable: mainScrollable,
    );
    await tester.tap(find.text('Beverages').first);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Browse · Beverages (2)'),
      250,
      scrollable: mainScrollable,
    );
    expect(find.text('Browse · Beverages (2)'), findsOneWidget);
    expect(find.text('Fresh Milk 1L'), findsOneWidget);
  });

  testWidgets('search shows suggestions, saves recent searches, and handles empty state',
      (WidgetTester tester) async {
    final store = RecentSearchesStore();

    await tester.pumpWidget(
      MaterialApp(
        home: ExploreScreen(recentSearchesStore: store),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'milk');
    await tester.pump();

    expect(find.text('Fresh Milk 1L'), findsWidgets);

    await tester.tap(find.text('Fresh Milk 1L').first);
    await tester.pumpAndSettle();

    expect(store.searches, contains('Fresh Milk 1L'));

    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('Recent Searches'), findsOneWidget);
    expect(find.text('Fresh Milk 1L'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'zzz-no-match');
    await tester.pump();

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('No matching sample products'),
      300,
      scrollable: mainScrollable,
    );
    expect(find.text('No matching sample products'), findsOneWidget);
  });

  testWidgets('sorts products by price and opens product details with alternatives',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TipidoApp(initialRoute: AppRoutes.explore),
    );

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Sort: Featured'),
      300,
      scrollable: mainScrollable,
    );
    await tester.tap(find.text('Sort: Featured'));
    await tester.pumpAndSettle();

    expect(find.text('Sort Products'), findsOneWidget);
    await tester.tap(find.text('Price: Low to High'));
    await tester.pumpAndSettle();

    expect(find.text('Sort: Price: Low to High'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('1 Liter Cooking Oil'),
      250,
      scrollable: mainScrollable,
    );
    await tester.tap(find.text('1 Liter Cooking Oil').first);
    await tester.pumpAndSettle();

    expect(find.text('Product Details'), findsOneWidget);
    expect(find.text('DESCRIPTION'), findsOneWidget);
    expect(find.text('LOWEST SAMPLE'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Budget-Friendly Alternatives'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Budget-Friendly Alternatives'), findsOneWidget);
    expect(find.text('Everyday Palm Oil (1L)'), findsOneWidget);
    expect(find.text('Save ₱15'), findsOneWidget);
  });
}
