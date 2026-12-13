import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';

void main() {
  testWidgets(
      'compare screen calculates lowest price, savings, excludes mismatch, and sorts at 393x852',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TipidoApp(initialRoute: AppRoutes.compare),
    );

    expect(find.text('Compare Prices'), findsOneWidget);
    expect(find.text('1L Milk'), findsWidgets);
    expect(find.text('LOWEST PRICE'), findsOneWidget);
    expect(find.text('₱89'), findsWidgets);
    expect(find.text('POTENTIAL SAVINGS'), findsOneWidget);
    expect(find.text('₱10'), findsOneWidget);

    final mainScrollable = find.byType(Scrollable).first;

    // Scroll down to verify cheapest listing, price differences, and mismatch notice.
    await tester.scrollUntilVisible(
      find.text('+₱10 vs lowest'),
      200,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();

    expect(find.text('CHEAPEST OPTION'), findsOneWidget);
    expect(find.text('Store B'), findsOneWidget);
    expect(find.text('Store A'), findsOneWidget);
    expect(find.text('Store C'), findsOneWidget);
    expect(find.text('+₱6 vs lowest'), findsOneWidget);
    expect(find.text('+₱10 vs lowest'), findsOneWidget);

    // Store D (500 ml mismatch) must be excluded from 1L Milk comparison.
    expect(find.text('Store D'), findsNothing);
    expect(
      find.textContaining('1 mismatched size/variant listing excluded'),
      findsOneWidget,
    );

    // Scroll back up to sort controls and Save Product button.
    await tester.scrollUntilVisible(
      find.text('Highest Price'),
      -200,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();

    // Sort by Highest Price updates header sort label.
    await tester.tap(find.text('Highest Price'));
    await tester.pumpAndSettle();
    expect(find.text('Sorted by highest price'), findsOneWidget);

    // Toggle Save Product button.
    await tester.tap(find.text('Save Product'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('compare screen handles missing price data and empty search', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TipidoApp(initialRoute: AppRoutes.compare),
    );

    // Search for the missing-price sample product.
    await tester.enterText(find.byType(TextField).first, 'Oat Milk');
    await tester.pumpAndSettle();

    expect(find.text('Organic Oat Milk 1L'), findsWidgets);
    expect(find.text('No comparable prices available'), findsOneWidget);
    expect(find.text('Price unavailable'), findsOneWidget);

    // Search with zero product matches shows empty state.
    await tester.enterText(find.byType(TextField).first, 'zzz-unknown');
    await tester.pumpAndSettle();

    expect(find.text('No matching products to compare'), findsOneWidget);
    await tester.tap(find.text('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('LOWEST PRICE'), findsOneWidget);
  });
}
