import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/firebase_setup.dart';
import '../models/auth_user.dart';

class AuthException implements Exception {
  const AuthException({
    required this.code,
    required this.message,
  });

  final String code;
  final String message;

  @override
  String toString() => 'AuthException($code): $message';
}

abstract class AuthService {
  bool get isConfigured;
  AuthUser? get currentUser;

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail({required String email});

  Future<void> signOut();
}

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth}) : _auth = firebaseAuth;

  final FirebaseAuth? _auth;

  @override
  bool get isConfigured => _auth != null || FirebaseSetup.isInitialized;

  FirebaseAuth _requireAuth() {
    if (!isConfigured) {
      throw const AuthException(
        code: 'firebase-not-configured',
        message: FirebaseSetup.missingConfigHint,
      );
    }
    return _auth ?? FirebaseAuth.instance;
  }

  AuthUser _mapUser(User user, {String? fallbackName}) {
    final name = user.displayName?.trim();
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: (name != null && name.isNotEmpty) ? name : fallbackName,
    );
  }

  @override
  AuthUser? get currentUser {
    if (!isConfigured) {
      return null;
    }
    final user = (_auth ?? FirebaseAuth.instance).currentUser;
    if (user == null) {
      return null;
    }
    return _mapUser(user);
  }

  Stream<AuthUser?> watchAuthState() {
    if (!isConfigured) {
      return Stream<AuthUser?>.value(null);
    }
    final auth = _auth ?? FirebaseAuth.instance;
    return auth.authStateChanges().map(
      (user) => user == null ? null : _mapUser(user),
    );
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final auth = _requireAuth();
    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          code: 'unknown',
          message: 'Unable to sign in right now. Please try again.',
        );
      }
      return _mapUser(user);
    } on FirebaseAuthException catch (error) {
      throw AuthException(
        code: error.code,
        message: mapFirebaseError(error.code),
      );
    }
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final auth = _requireAuth();
    final trimmedName = fullName.trim();
    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          code: 'unknown',
          message: 'Unable to create your account right now. Please try again.',
        );
      }
      if (trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
      }
      return _mapUser(user, fallbackName: trimmedName);
    } on FirebaseAuthException catch (error) {
      throw AuthException(
        code: error.code,
        message: mapFirebaseError(error.code),
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    final auth = _requireAuth();
    try {
      await auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthException(
        code: error.code,
        message: mapFirebaseError(error.code),
      );
    }
  }

  @override
  Future<void> signOut() async {
    if (!isConfigured) {
      return;
    }
    final auth = _auth ?? FirebaseAuth.instance;
    try {
      await auth.signOut();
    } on FirebaseAuthException catch (error) {
      throw AuthException(
        code: error.code,
        message: mapFirebaseError(error.code),
      );
    }
  }

  static String mapFirebaseError(String code) {
    switch (code) {
      case 'firebase-not-configured':
        return FirebaseSetup.missingConfigHint;
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled. Contact support for help.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password. Please check and try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Please choose a stronger password (at least 6 characters).';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase Authentication.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your internet connection and try again.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

class AuthServiceScope extends InheritedWidget {
  const AuthServiceScope({
    super.key,
    required this.authService,
    required super.child,
  });

  final AuthService authService;

  static AuthService of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AuthServiceScope>();
    assert(scope != null, 'AuthServiceScope not found in widget tree.');
    return scope!.authService;
  }

  @override
  bool updateShouldNotify(AuthServiceScope oldWidget) {
    return authService != oldWidget.authService;
  }
}
