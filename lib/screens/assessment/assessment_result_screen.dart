import 'package:flutter/material.dart';
import '../../agents/recommendation_agent.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/assessment_model.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/primary_button.dart';
import '../activities/activity_player_screen.dart';
import '../emergency/emergency_support_screen.dart';
import '../shell/main_shell_screen.dart';

class AssessmentResultScreen extends StatelessWidget {
  final AssessmentRecord assessment;
  final RecommendationResult recommendationResult;
  final bool navigateToShellOnDone;

  const AssessmentResultScreen({
    super.key,
    required this.assessment,
    required this.recommendationResult,
    this.navigateToShellOnDone = false,
  });

  @override
  Widget build(BuildContext context) {
    final isUrgent = assessment.safetyTriggered ||
        recommendationResult.safetyDecision.isUrgent;
    final needsPro = recommendationResult.safetyDecision.requiresProfessionalCare;

    return Scaffold(
      appBar: AppBar(title: const Text('Reflection Summary')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GradientCard(
                  borderColor: isUrgent
                      ? AppColors.urgentRed
                      : (needsPro
                          ? AppColors.warningWarm
                          : AppColors.primaryPurple.withValues(alpha: 0.35)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        assessment.type.title,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Score: ${assessment.totalScore} / ${assessment.maxScore} • ${assessment.severityBand.label}',
                        style: TextStyle(
                          color: isUrgent
                              ? AppColors.urgentRed
                              : AppColors.primaryPurple,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        assessment.summaryText,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (isUrgent || needsPro) ...[
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          style: isUrgent
                              ? ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.urgentRed,
                                )
                              : null,
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => EmergencySupportScreen(
                                  triggeredReasons: recommendationResult
                                      .safetyDecision.reasons,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.support_agent_rounded),
                          label: Text(
                            isUrgent
                                ? 'Open Emergency Support (14416 / 112)'
                                : 'View Professional & Helpline Care',
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isUrgent
                      ? 'Immediate Support Steps'
                      : 'Recommended & Extra Activities',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  recommendationResult.record.rationale,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                ...recommendationResult.activities.map(
                  (act) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GradientCard(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ActivityPlayerScreen(activity: act),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_circle_fill_rounded,
                            color: AppColors.primaryPurple,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  act.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${act.category.label} • ${act.durationMinutes} min',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const DisclaimerBanner(),
                const SizedBox(height: 18),
                PrimaryButton(
                  label: navigateToShellOnDone
                      ? 'Go to My Dashboard'
                      : 'Done',
                  onPressed: () {
                    if (navigateToShellOnDone) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (_) => const MainShellScreen(),
                        ),
                        (_) => false,
                      );
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
