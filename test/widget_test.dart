import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, isTrue);
    expect(materialApp.theme?.scaffoldBackgroundColor, AppColors.bgPrimary);
  });
}
