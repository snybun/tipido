import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/firebase_setup.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await FirebaseSetup.tryInitialize(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    await FirebaseSetup.tryInitialize();
  }
  runApp(const TipidoApp());
}
