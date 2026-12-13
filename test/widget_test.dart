import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_constants.dart';
import 'package:tipido/core/theme/app_colors.dart';

void main() {
  testWidgets('TipidoApp renders initial screen with Material 3 theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TipidoApp());

    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.splashSubtitle), findsOneWidget);
    expect(find.text(AppConstants.splashLoadingLabel), findsOneWidget);
    expect(find.text('Preview Design System'), findsOneWidget);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, isTrue);
    expect(materialApp.theme?.scaffoldBackgroundColor, AppColors.bgPrimary);
  });

  testWidgets('Theme preview screen displays Tipido design system components', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TipidoApp());

    await tester.tap(find.text('Preview Design System'));
    await tester.pumpAndSettle();

    expect(find.text('Design System'), findsOneWidget);
    expect(find.text('Tipido Design System'), findsOneWidget);
    expect(find.text('COLORS'), findsOneWidget);
    expect(find.text('TYPOGRAPHY'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Compare Price'), 300);
    expect(find.text('Compare Price'), findsOneWidget);
    expect(find.text('View Categories'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('MINIMAL LINE ICONS'), 300);
    expect(find.text('MINIMAL LINE ICONS'), findsOneWidget);
  });
}
