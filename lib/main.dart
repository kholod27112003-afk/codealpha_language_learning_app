import 'package:flutter/material.dart';

import 'app.dart';
import 'injector.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Injector.setup();
  runApp(const LanguageLearningApp());
}
