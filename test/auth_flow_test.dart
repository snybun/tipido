import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/features/auth/models/auth_user.dart';
import 'package:tipido/features/auth/services/auth_service.dart';

class _FakeAuthService implements AuthService {
  _FakeAuthService({
    this.signInError,
    this.signInCompleter,
  });

  @override
  bool get isConfigured => true;

  final AuthException? signInError;
  final Completer<void>? signInCompleter;

  AuthUser? _currentUser;
  String? lastResetEmail;
  bool signedOut = false;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (signInCompleter != null) {
      await signInCompleter!.future;
    }
    if (signInError != null) {
      throw signInError!;
    }
    _currentUser = AuthUser(
      uid: 'test-uid',
      email: email.trim(),
      displayName: 'Alex Rivera',
    );
    return _currentUser!;
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _currentUser = AuthUser(
      uid: 'new-uid',
      email: email.trim(),
      displayName: fullName.trim(),
    );
    return _currentUser!;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    lastResetEmail = email.trim();
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
    _currentUser = null;
  }
}

void main() {
  testWidgets('login validates email and password and toggles visibility', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TipidoApp(
        authService: _FakeAuthService(),
        initialRoute: AppRoutes.login,
      ),
    );

    await tester.tap(find.text('Log In'));
    await tester.pump();

    expect(find.text('Email address is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'bad-email');
    await tester.tap(find.text('Log In'));
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    final passwordFieldBefore = tester.widget<TextField>(
      find.byType(TextField).at(1),
    );
    expect(passwordFieldBefore.obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();

    final passwordFieldAfter = tester.widget<TextField>(
      find.byType(TextField).at(1),
    );
    expect(passwordFieldAfter.obscureText, isFalse);
  });

  testWidgets('login shows loading state and displays authentication errors', (
    WidgetTester tester,
  ) async {
    final completer = Completer<void>();
    final fakeAuth = _FakeAuthService(
      signInCompleter: completer,
      signInError: const AuthException(
        code: 'invalid-credential',
        message: 'Incorrect email or password. Please check and try again.',
      ),
    );

    await tester.pumpWidget(
      TipidoApp(
        authService: fakeAuth,
        initialRoute: AppRoutes.login,
      ),
    );

    await tester.enterText(find.byType(TextField).at(0), 'alex@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'wrongpass');
    await tester.tap(find.text('Log In'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();

    expect(
      find.text('Incorrect email or password. Please check and try again.'),
      findsOneWidget,
    );
  });

  testWidgets('unconfigured Firebase reports missing config honestly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TipidoApp(
        authService: FirebaseAuthService(),
        initialRoute: AppRoutes.login,
      ),
    );

    expect(find.textContaining('google-services.json'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'alex@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    await tester.ensureVisible(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    // Still on LoginScreen with explicit error — never fakes signed-in state.
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.textContaining('google-services.json'), findsNWidgets(2));
  });

  testWidgets('registration checks password confirmation and logs out cleanly',
      (WidgetTester tester) async {
    final fakeAuth = _FakeAuthService();

    await tester.pumpWidget(
      TipidoApp(
        authService: fakeAuth,
        initialRoute: AppRoutes.login,
      ),
    );

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Alex Rivera');
    await tester.enterText(find.byType(TextField).at(1), 'alex@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'secret123');
    await tester.enterText(find.byType(TextField).at(3), 'mismatch');

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(3), 'secret123');
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Hi, Alex'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Alex Rivera'), findsOneWidget);
    final drawerList = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );
    final logoutFinder = find.text('Logout');
    await tester.scrollUntilVisible(
      logoutFinder,
      120,
      scrollable: drawerList,
    );
    await tester.tap(logoutFinder);
    await tester.pumpAndSettle();

    expect(fakeAuth.signedOut, isTrue);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('forgot password validates email and confirms recovery email', (
    WidgetTester tester,
  ) async {
    final fakeAuth = _FakeAuthService();

    await tester.pumpWidget(
      TipidoApp(
        authService: fakeAuth,
        initialRoute: AppRoutes.login,
      ),
    );

    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    expect(find.text('Reset password'), findsOneWidget);

    await tester.tap(find.text('Send Reset Link'));
    await tester.pump();
    expect(find.text('Email address is required.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'alex@example.com');
    await tester.tap(find.text('Send Reset Link'));
    await tester.pumpAndSettle();

    expect(fakeAuth.lastResetEmail, 'alex@example.com');
    expect(
      find.textContaining('Password reset link sent to alex@example.com'),
      findsOneWidget,
    );
  });
}
