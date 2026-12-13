import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/firebase_setup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseSetup.tryInitialize();
  runApp(const TipidoApp());
}
