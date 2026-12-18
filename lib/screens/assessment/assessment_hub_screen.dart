import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/assessment_instruments.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../state/app_state.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/gradient_card.dart';
import 'assessment_runner_screen.dart';

class AssessmentHubScreen extends StatelessWidget {
  const AssessmentHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final history = appState.assessments;

    return Scaffold(
      appBar: AppBar(title: const Text('Mental Health Assessments')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DisclaimerBanner(
                  text:
                      'Assessments use validated screening tools (including EPDS, PSS-4, GAD-2). They support self-reflection and care planning, not medical diagnosis.',
                ),
                const SizedBox(height: 16),
                Text(
                  'Choose a Voluntary Reflection',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ...AssessmentType.values.map(
                  (type) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GradientCard(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => AssessmentRunnerScreen(type: type),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.lightLavender,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.quiz_outlined,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  type.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  type.subtitle,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppColors.primaryPurple,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Recent Assessment History',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (history.isEmpty)
                  const EmptyStateView(
                    icon: Icons.history_rounded,
                    title: 'No completed reflections yet',
                    subtitle:
                        'Select any check-in above to receive tailored, recovery-safe wellness suggestions.',
                  )
                else
                  ...history.take(8).map(
                        (rec) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GradientCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        rec.type.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: rec.safetyTriggered
                                            ? AppColors.urgentSurface
                                            : AppColors.lightLavender,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${rec.totalScore}/${rec.maxScore}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: rec.safetyTriggered
                                              ? AppColors.urgentRed
                                              : AppColors.primaryPurple,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${rec.severityBand.label} • ${DateFormat('dd MMM, h:mm a').format(rec.createdAt)}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
