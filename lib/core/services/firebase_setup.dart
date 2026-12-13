import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class FirebaseSetup {
  FirebaseSetup._();

  static bool _isInitialized = false;
  static String? _errorMessage;

  static bool get isInitialized => _isInitialized || Firebase.apps.isNotEmpty;
  static bool get isAuthAvailable => isInitialized;
  static bool get isFirestoreAvailable => isInitialized;
  static bool get isStorageAvailable => isInitialized;
  static bool get isMessagingAvailable => isInitialized;
  static String? get errorMessage => _errorMessage;

  static const String missingConfigHint =
      'Firebase is not configured yet. Add android/app/google-services.json '
      'and lib/firebase_options.dart (using flutterfire configure) to connect '
      'Firebase Authentication, Cloud Firestore, and Firebase Storage.';

  static Future<bool> tryInitialize({FirebaseOptions? options}) async {
    if (Firebase.apps.isNotEmpty) {
      _isInitialized = true;
      _errorMessage = null;
      _configureFirestoreDefaults();
      return true;
    }

    try {
      await Firebase.initializeApp(options: options);
      _isInitialized = true;
      _errorMessage = null;
      _configureFirestoreDefaults();
      return true;
    } catch (error) {
      _isInitialized = false;
      _errorMessage = error.toString();
      return false;
    }
  }

  static void _configureFirestoreDefaults() {
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
    } catch (_) {
      // Ignore if Firestore settings were already locked in this session.
    }
  }
}
