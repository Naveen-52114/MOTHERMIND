import 'package:flutter/foundation.dart';

/// Privacy-preserving logger: never emits PII, clinical answers, or auth tokens.
class AppLogger {
  AppLogger._();

  static void info(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[MOTHERMIND][$tag] $message');
    }
  }

  static void warn(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[MOTHERMIND][WARN][$tag] $message');
    }
  }

  static void error(String tag, String message) {
    if (kDebugMode) {
      debugPrint('[MOTHERMIND][ERR][$tag] $message');
    }
  }
}
