import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = Services.real();
  await services.init(); // theme etc. before the first frame: no flicker
  runApp(WiremitApp(services));
}
