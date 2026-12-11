import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/user_service.dart';

Future<void> main() async {
  // Wajib sebelum memakai plugin di luar runApp.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await UserService.muat();
  runApp(const MyApp());
}
