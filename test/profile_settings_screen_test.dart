import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tipido/app.dart';
import 'package:tipido/core/constants/app_routes.dart';
import 'package:tipido/features/auth/models/auth_user.dart';
import 'package:tipido/features/auth/services/auth_service.dart';
import 'package:tipido/features/notifications/state/notification_store.dart';
import 'package:tipido/features/profile/models/profile_models.dart';
import 'package:tipido/features/profile/state/profile_store.dart';

class _TestProfileAuthService implements AuthService {
  _TestProfileAuthService({this.user});

  AuthUser? user;
  bool signedOut = false;
  String? lastResetEmail;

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
  Future<void> sendPasswordResetEmail({required String email}) async {
    lastResetEmail = email;
  }

  @override
  Future<void> signOut() async {
    signedOut = true;
    user = null;
  }
}

void main() {
  testWidgets(
      'profile screen displays user details, edits name, selects picture, and manages password at 393x852',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authService = _TestProfileAuthService(
      user: const AuthUser(
        uid: 'uid-alex-101',
        email: 'alex@tipido.app',
        displayName: 'Alex Rivera',
      ),
    );
    final profileStore = ProfileStore();

    await tester.pumpWidget(
      TipidoApp(
        authService: authService,
        profileStore: profileStore,
        initialRoute: AppRoutes.profile,
      ),
    );

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Alex Rivera'), findsWidgets);
    expect(find.text('alex@tipido.app'), findsWidgets);
    expect(find.text('uid••••101'), findsOneWidget);

    // Edit full name.
    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    final editFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(editFields.at(0), 'Alex M. Rivera');
    await tester.tap(find.text('Save Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Alex M. Rivera'), findsWidgets);

    // Select a preset profile picture.
    await tester.tap(find.text('Change photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saver'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Picture'));
    await tester.pumpAndSettle();

    expect(
      profileStore.resolveProfile(authService.currentUser).photoSelection.preset,
      ProfileAvatarPreset.mintWallet,
    );

    // Open Password Management, validate mismatch, and send password reset email.
    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Password Management'),
      250,
      scrollable: mainScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Password Management'));
    await tester.pumpAndSettle();

    final pwdFields = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(TextField),
    );
    await tester.enterText(pwdFields.at(0), 'secret123');
    await tester.enterText(pwdFields.at(1), 'different');
    await tester.tap(find.text('Update Password'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.tap(find.text('Send Reset Email'));
    await tester.pumpAndSettle();
    expect(authService.lastResetEmail, 'alex@tipido.app');
    expect(
      find.text('Password reset link sent to alex@tipido.app.'),
      findsOneWidget,
    );
  });

  testWidgets(
      'settings screen opens privacy, about, notification preferences, and logs out cleanly at 393x852',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authService = _TestProfileAuthService(
      user: const AuthUser(
        uid: 'uid-alex-101',
        email: 'alex@tipido.app',
        displayName: 'Alex Rivera',
      ),
    );
    final profileStore = ProfileStore();
    profileStore.updateFullName(uid: 'uid-alex-101', fullName: 'Alex Custom');
    final notificationStore = NotificationStore();

    await tester.pumpWidget(
      TipidoApp(
        authService: authService,
        profileStore: profileStore,
        notificationStore: notificationStore,
        initialRoute: AppRoutes.settings,
      ),
    );

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Alex Custom'), findsOneWidget);
    expect(find.text('5/5 on'), findsOneWidget);

    // Open Privacy & Data screen.
    final mainScrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Privacy & Data'),
      250,
      scrollable: mainScrollable,
    );
    await tester.tap(find.text('Privacy & Data'));
    await tester.pumpAndSettle();
    expect(find.text('Private by Design'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // Open About Tipido screen.
    await tester.scrollUntilVisible(
      find.text('About Tipido'),
      250,
      scrollable: mainScrollable,
    );
    await tester.tap(find.text('About Tipido'));
    await tester.pumpAndSettle();
    expect(find.text('Compare Smart. Spend Less. Live Better.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    // Log out from Settings clears private overrides and routes to Login.
    await tester.scrollUntilVisible(
      find.text('Log Out'),
      250,
      scrollable: mainScrollable,
    );
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    expect(authService.signedOut, isTrue);
    expect(find.text('Welcome back'), findsOneWidget);
    // Verify private name override was cleared on sign-out.
    expect(
      profileStore
          .resolveProfile(
            const AuthUser(
              uid: 'uid-alex-101',
              email: 'alex@tipido.app',
              displayName: 'Alex Rivera',
            ),
          )
          .fullName,
      'Alex Rivera',
    );
  });
}
