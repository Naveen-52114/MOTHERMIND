import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/utils/app_logger.dart';
import 'firebase_bootstrap.dart';

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final GoogleSignIn _googleSignIn;

  /// Optional [serverClientId] (Web OAuth 2.0 Client ID) can be supplied if
  /// Google OAuth runs under a separate GCP project whitelisted in Firebase Auth.
  AuthService({String? serverClientId})
      : _googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
          serverClientId: serverClientId,
        );

  User? get currentUser {
    if (!FirebaseBootstrap.isReady) return null;
    return FirebaseAuth.instance.currentUser;
  }

  Stream<User?> authStateChanges() {
    if (!FirebaseBootstrap.isReady) {
      return const Stream<User?>.empty();
    }
    return FirebaseAuth.instance.authStateChanges();
  }

  Future<User> signInWithGoogle() async {
    if (!FirebaseBootstrap.isReady) {
      throw AuthException(
        FirebaseBootstrap.errorMessage ??
            'Firebase Authentication is not configured yet. Add android/app/google-services.json and rebuild.',
      );
    }

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AuthException('Google Sign-In was cancelled.');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        throw const AuthException('Unable to obtain Google credentials.');
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthException('Sign-in completed without a valid user.');
      }
      AppLogger.info('AuthService', 'Google Sign-In succeeded.');
      return user;
    } on AuthException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      AppLogger.error('AuthService', 'FirebaseAuthException: ${e.code}');
      throw AuthException(_friendlyAuthError(e.code));
    } on PlatformException catch (e) {
      AppLogger.error('AuthService', 'PlatformException: ${e.code}');
      final details = '${e.code} ${e.message ?? ''}'.trim();
      if (details.contains('10') || details.toLowerCase().contains('developer')) {
        throw AuthException(
          'Google Sign-In config error ($details). Register SHA-1 in Firebase Console for com.example.mothermind and update google-services.json.',
        );
      }
      if (details.contains('12500')) {
        throw AuthException(
          'Google Sign-In blocked ($details). Set Support Email & OAuth Consent Screen in Firebase/Google Cloud Console.',
        );
      }
      throw AuthException('Google Sign-In error ($details).');
    } catch (e) {
      AppLogger.error('AuthService', 'Google Sign-In failed.');
      throw AuthException(
        'Google Sign-In failed ($e). Check internet and Firebase SHA-1 setup.',
      );
    }
  }

  Future<String?> getIdToken() async {
    if (!FirebaseBootstrap.isReady) return null;
    return FirebaseAuth.instance.currentUser?.getIdToken();
  }

  Future<void> signOut() async {
    if (!FirebaseBootstrap.isReady) return;
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await FirebaseAuth.instance.signOut();
    AppLogger.info('AuthService', 'User signed out.');
  }

  Future<void> deleteFirebaseAuthUser() async {
    if (!FirebaseBootstrap.isReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        // Reauthenticate silently or via Google prompt before deleting
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          throw const AuthException('Re-authentication cancelled.');
        }
        final googleAuth = await googleUser.authentication;
        final cred = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await user.reauthenticateWithCredential(cred);
        await user.delete();
      } else {
        throw AuthException(_friendlyAuthError(e.code));
      }
    }
    try {
      await _googleSignIn.disconnect();
    } catch (_) {}
  }

  String _friendlyAuthError(String code) {
    switch (code) {
      case 'network-request-failed':
        return 'No internet connection. Emergency assistance remains available offline.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'account-exists-with-different-credential':
        return 'Account exists with different sign-in credentials.';
      default:
        return 'Authentication error ($code). Please try again.';
    }
  }
}
