import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../state/app_state.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/gradient_card.dart';

/// Fully functional offline and without authentication.
class EmergencySupportScreen extends StatelessWidget {
  final List<String> triggeredReasons;

  const EmergencySupportScreen({
    super.key,
    this.triggeredReasons = const [],
  });

  Future<void> _callNumber(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please dial $number directly on your phone.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    AppState? appState;
    try {
      appState = context.watch<AppState>();
    } catch (_) {
      appState = null;
    }
    final trustedName = appState?.profile?.trustedContactName ?? '';
    final trustedPhone = appState?.profile?.trustedContactPhone ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency & Urgent Support'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 18),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (triggeredReasons.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.urgentSurface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.urgentRed),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Immediate Professional Care Recommended',
                          style: TextStyle(
                            color: AppColors.urgentRed,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...triggeredReasons.map(
                          (r) => Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text('• $r'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                GradientCard(
                  borderColor: AppColors.urgentRed.withValues(alpha: 0.45),
                  gradient: const LinearGradient(
                    colors: [AppColors.urgentSurface, Colors.white],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '24/7 Helplines (Available Offline)',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: AppColors.urgentRed,
                            ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'If you feel overwhelmed, unsafe, or have thoughts of harming yourself or your baby, please reach out right now. You are not alone and help is available.',
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () =>
                            _callNumber(context, AppConstants.teleManasNumber),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryPurple,
                        ),
                        icon: const Icon(Icons.support_agent_rounded),
                        label: const Text(
                          'Call India Tele-MANAS: 14416 (24/7 Free)',
                        ),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () =>
                            _callNumber(context, AppConstants.emergencyNumber),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.urgentRed,
                        ),
                        icon: const Icon(Icons.local_hospital_rounded),
                        label: const Text('Call India Emergency: 112'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Trusted Person Support',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        trustedPhone.isNotEmpty
                            ? 'Reach out to ${trustedName.isEmpty ? "your trusted contact" : trustedName} ($trustedPhone) so someone can be with you and help care for your baby right now.'
                            : 'Ask a family member, partner, or trusted friend to stay beside you right now while you contact a doctor or helpline.',
                      ),
                      if (trustedPhone.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: () => _callNumber(context, trustedPhone),
                          icon: const Icon(Icons.call_rounded),
                          label: Text(
                            'Call ${trustedName.isEmpty ? "Trusted Contact" : trustedName}',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Professional Consultation Guidance',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '• Contact your OB-GYN, pediatrician, or family physician for a same-day postpartum mental health review.\n'
                        '• Visit the nearest hospital emergency department immediately if you notice confusion, hearing/seeing things others do not, or severe inability to sleep for multiple days.\n'
                        '• Postpartum mood and anxiety conditions are medical and treatable—seeking early help protects both you and your baby.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const DisclaimerBanner(compact: false),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
