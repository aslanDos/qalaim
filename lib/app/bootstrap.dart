import 'package:flutter/widgets.dart';

import 'app.dart';
import 'di/dependency_injection.dart';

/// Initialize persistent settings and dependencies before the first frame.
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const QalaimApp());
}
