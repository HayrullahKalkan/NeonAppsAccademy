import 'package:flutter/material.dart';

import 'app.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp(storage: SharedPreferencesStorageService()));
}
