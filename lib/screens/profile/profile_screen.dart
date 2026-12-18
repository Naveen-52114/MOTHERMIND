import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../state/app_state.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/gradient_card.dart';
import '../notifications/notification_settings_screen.dart';
import '../welcome/welcome_screen.dart';
import 'consent_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showPolicyDialog(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(content)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account & All Health Data?'),
        content: const Text(
          'This will permanently delete your MOTHERMIND profile, assessment history, mood logs, activity history, feedback, and preferences from Firebase. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.urgentRed,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete Permanently'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      try {
        await context.read<AppState>().deleteAccountAndData();
        if (context.mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const WelcomeScreen()),
            (_) => false,
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not complete deletion: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.profile;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Privacy')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: AppColors.lightLavender,
                            child: Text(
                              (profile?.fullName.isNotEmpty ?? false)
                                  ? profile!.fullName[0].toUpperCase()
                                  : 'M',
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile?.fullName ??
                                      appState.currentDisplayName ??
                                      'Mother',
                                  style:
                                      Theme.of(context).textTheme.titleLarge,
                                ),
                                if (appState.currentUserEmail != null)
                                  Text(
                                    appState.currentUserEmail!,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit Profile',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const ConsentProfileScreen(),
                                ),
                              );
                            },
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                        ],
                      ),
                      if (profile != null) ...[
                        const Divider(height: 24),
                        Text(
                          'Delivery Date: ${DateFormat('dd MMM yyyy').format(profile.deliveryDate)} (${profile.postpartumDays} days postpartum)',
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Recovery Status: ${profile.physicalRecoveryStatus.label}',
                        ),
                        const SizedBox(height: 4),
                        Text('Preferred Language: ${profile.preferredLanguage}'),
                        const SizedBox(height: 4),
                        Text('Support Circle: ${profile.familySupportLevel.label}'),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GradientCard(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.edit_note_rounded),
                        title: const Text('Update Profile & Recovery Status'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const ConsentProfileScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.notifications_outlined),
                        title: const Text('Notification Preferences'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const NotificationSettingsScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: const Text('Privacy Policy'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showPolicyDialog(
                          context,
                          'Privacy Policy',
                          AppConstants.privacyPolicyText,
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: const Text('Terms of Service'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showPolicyDialog(
                          context,
                          'Terms of Service',
                          AppConstants.termsOfServiceText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const DisclaimerBanner(compact: false),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () async {
                    await appState.signOut();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const WelcomeScreen(),
                        ),
                        (_) => false,
                      );
                    }
                  },
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out Securely'),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.urgentRed,
                  ),
                  onPressed: () => _confirmDeleteAccount(context),
                  icon: const Icon(Icons.delete_forever_outlined),
                  label: const Text('Delete Account & All Health Data'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
