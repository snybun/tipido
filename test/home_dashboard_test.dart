import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/features/auth/models/auth_user.dart';
import 'package:tipido/features/auth/services/auth_service.dart';
import 'package:tipido/features/home/screens/home_screen.dart';
import 'package:tipido/features/home/widgets/dashboard_states.dart';

class _TestHomeAuthService implements AuthService {
  _TestHomeAuthService({this.user});

  AuthUser? user;
  bool signedOut = false;

  @override
  bool get isConfigured => true;

  @override
  AuthUser? get currentUser => user;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    user = AuthUser(uid: 'u1', email: email, displayName: 'Alex Rivera');
    return user!;
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    user = AuthUser(uid: 'u1', email: email, displayName: fullName);
    return user!;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {}

  @override
  Future<void> signOut() async {
    signedOut = true;
    user = null;
  }
}

void main() {
  testWidgets('home dashboard displays greeting, budget, categories, and items',
      (WidgetTester tester) async {
    final authService = _TestHomeAuthService(
      user: const AuthUser(
        uid: 'u1',
        email: 'alex@example.com',
        displayName: 'Alex Rivera',
      ),
    );

    await tester.pumpWidget(
      TipidoApp(
        authService: authService,
        initialRoute: AppRoutes.home,
      ),
    );

    expect(find.text('Hi, Alex'), findsOneWidget);
    expect(find.text('MONTHLY BUDGET'), findsOneWidget);
    expect(find.text('₱8,420'), findsOneWidget);
    expect(find.text('TOTAL SAVINGS'), findsOneWidget);
    expect(find.text('₱1,340'), findsOneWidget);
    expect(find.text('Popular Categories'), findsOneWidget);
    expect(find.text('Groceries'), findsOneWidget);
    expect(find.text('Pantry'), findsOneWidget);
    expect(find.text('Dairy'), findsOneWidget);
    expect(find.text('Home Care'), findsOneWidget);
    expect(find.text('Featured Affordable'), findsOneWidget);

    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Recently Viewed'),
      300,
      scrollable: mainScrollable,
    );
    expect(find.text('Recently Viewed'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Recommended Products'),
      300,
      scrollable: mainScrollable,
    );
    expect(find.text('Recommended Products'), findsOneWidget);
    expect(find.text('Fresh Milk 1L'), findsOneWidget);
  });

  testWidgets('search shows empty state and resets cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TipidoApp(
        authService: _TestHomeAuthService(),
        initialRoute: AppRoutes.home,
      ),
    );

    expect(find.text('Hi, Smart Saver'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'nonexistent-item');
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Reset filters'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('No matching sample items'), findsOneWidget);

    await tester.ensureVisible(find.text('Reset filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset filters'));
    await tester.pump();

    expect(find.text('Featured Affordable'), findsOneWidget);
  });

  testWidgets('home dashboard renders loading skeleton state', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      AuthServiceScope(
        authService: _TestHomeAuthService(),
        child: const MaterialApp(
          home: HomeScreen(initialLoading: true),
        ),
      ),
    );

    expect(find.byType(DashboardLoadingView), findsOneWidget);
  });

  testWidgets('hamburger drawer displays all 12 items and navigates screens', (
    WidgetTester tester,
  ) async {
    final authService = _TestHomeAuthService(
      user: const AuthUser(
        uid: 'u1',
        email: 'alex@example.com',
        displayName: 'Alex Rivera',
      ),
    );

    await tester.pumpWidget(
      TipidoApp(
        authService: authService,
        initialRoute: AppRoutes.home,
      ),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Alex Rivera'), findsOneWidget);

    const expectedItems = [
      'Home',
      'Explore',
      'Compare Prices',
      'My Budget',
      'Shopping List',
      'Expense Tracker',
      'Favorites',
      'Notifications',
      'Profile',
      'Settings',
      'About',
      'Logout',
    ];

    final drawerList = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );

    for (final label in expectedItems) {
      await tester.scrollUntilVisible(
        find.text(label),
        120,
        scrollable: drawerList,
      );
      expect(find.text(label), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.text('Compare Prices'),
      -120,
      scrollable: drawerList,
    );
    await tester.tap(find.text('Compare Prices'));
    await tester.pumpAndSettle();

    expect(find.text('Compare Prices'), findsWidgets);
    expect(find.text('Back to Home'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Logout'),
      120,
      scrollable: drawerList,
    );
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(authService.signedOut, isTrue);
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
