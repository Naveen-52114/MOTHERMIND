import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../state/app_state.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/mothermind_logo.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/primary_button.dart';
import '../emergency/emergency_support_screen.dart';
import '../profile/consent_profile_screen.dart';
import '../shell/main_shell_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  String? _localError;

  Future<void> _handleGoogleSignIn() async {
    setState(() => _localError = null);
    final appState = context.read<AppState>();
    try {
      final hasProfile = await appState.signInWithGoogle();
      if (!mounted) return;
      if (hasProfile) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const MainShellScreen()),
          (_) => false,
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => const ConsentProfileScreen(isInitialSetup: true),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _localError = e.toString());
    }
  }

  void _openEmergencySupport() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const EmergencySupportScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.softLavenderGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: ResponsiveContainer(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OfflineBanner(isOnline: appState.isOnline),
                    const Center(
                      child: MotherMindLogo(size: 74, showWordmark: true),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      AppConstants.tagline,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),
                    GradientCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Private, Google-Protected Access',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Continue with your Google account to securely save your postpartum reflections, wellness plan, and progress under your private profile.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 20),
                          if (_localError != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              margin: const EdgeInsets.only(bottom: 14),
                              decoration: BoxDecoration(
                                color: AppColors.urgentSurface,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                _localError!,
                                style: const TextStyle(
                                  color: AppColors.urgentRed,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ],
                          PrimaryButton(
                            label: 'Continue with Google',
                            icon: Icons.login_rounded,
                            isLoading: appState.isLoading,
                            onPressed: _handleGoogleSignIn,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    GradientCard(
                      borderColor: AppColors.urgentRed.withValues(alpha: 0.35),
                      gradient: const LinearGradient(
                        colors: [AppColors.urgentSurface, Colors.white],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.health_and_safety_rounded,
                                color: AppColors.urgentRed,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Need Urgent Help Right Now?',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(color: AppColors.urgentRed),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Emergency helplines (Tele-MANAS 14416 & India Emergency 112) and consultation guidance are always available without signing in or internet.',
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: _openEmergencySupport,
                            icon: const Icon(Icons.phone_in_talk_rounded),
                            label: const Text('Open Emergency Assistance'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.urgentRed,
                              side: const BorderSide(color: AppColors.urgentRed),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    const DisclaimerBanner(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
