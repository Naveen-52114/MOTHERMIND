import 'package:flutter/material.dart';
import 'app.dart';
import 'services/firebase_bootstrap.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize();
  try {
    await NotificationService.instance.initialize();
  } catch (_) {}
  runApp(const MotherMindApp());
}
