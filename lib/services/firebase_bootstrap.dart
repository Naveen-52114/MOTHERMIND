import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../core/utils/app_logger.dart';

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool isReady = false;
  static String? errorMessage;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      isReady = true;
      errorMessage = null;
      AppLogger.info('FirebaseBootstrap', 'Firebase initialized with offline persistence.');
    } catch (e) {
      isReady = false;
      errorMessage =
          'Firebase is not yet configured for this build (missing google-services.json or project credentials). Offline Emergency Assistance remains fully available.';
      AppLogger.warn('FirebaseBootstrap', 'Firebase initialization skipped or incomplete.');
    }
  }
}
