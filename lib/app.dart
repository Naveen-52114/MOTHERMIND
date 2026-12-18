import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'screens/profile/consent_profile_screen.dart';
import 'screens/shell/main_shell_screen.dart';
import 'screens/welcome/welcome_screen.dart';
import 'services/auth_service.dart';
import 'services/connectivity_service.dart';
import 'services/firestore_service.dart';
import 'state/app_state.dart';

class MotherMindApp extends StatelessWidget {
  final AppState? prebuiltState;

  const MotherMindApp({super.key, this.prebuiltState});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) {
        if (prebuiltState != null) return prebuiltState!;
        final state = AppState(
          authService: AuthService(
            serverClientId:
                '738321777066-k7rshfg6p2i7asue7h7uq3aigs4eeseu.apps.googleusercontent.com',
          ),
          firestoreService: FirestoreService(),
          connectivityService: ConnectivityService(),
        );
        state.initialize();
        return state;
      },
      child: MaterialApp(
        title: 'MOTHERMIND',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme(),
        home: const _RootRouter(),
      ),
    );
  }
}

class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    if (appState.isLoading && appState.currentUid != null && appState.profile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (appState.currentUid != null) {
      if (appState.profile != null && appState.profile!.consentAccepted) {
        return const MainShellScreen();
      }
      return const ConsentProfileScreen(isInitialSetup: true);
    }

    return const WelcomeScreen();
  }
}
