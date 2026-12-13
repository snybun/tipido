import 'package:firebase_core/firebase_core.dart';

class FirebaseSetup {
  FirebaseSetup._();

  static bool _isInitialized = false;
  static String? _errorMessage;

  static bool get isInitialized => _isInitialized || Firebase.apps.isNotEmpty;
  static String? get errorMessage => _errorMessage;

  static const String missingConfigHint =
      'Firebase is not configured yet. Add android/app/google-services.json '
      'and lib/firebase_options.dart (using flutterfire configure) to connect '
      'Firebase Authentication.';

  static Future<bool> tryInitialize() async {
    if (Firebase.apps.isNotEmpty) {
      _isInitialized = true;
      _errorMessage = null;
      return true;
    }

    try {
      await Firebase.initializeApp();
      _isInitialized = true;
      _errorMessage = null;
      return true;
    } catch (error) {
      _isInitialized = false;
      _errorMessage = error.toString();
      return false;
    }
  }
}
