import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/activity_catalog.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/wellness_activity.dart';
import '../../state/app_state.dart';
import '../../widgets/gradient_card.dart';
import '../emergency/emergency_support_screen.dart';
import 'activity_player_screen.dart';

class ActivitiesHubScreen extends StatelessWidget {
  const ActivitiesHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final canDoPhysical =
        appState.profile?.physicalRecoveryStatus.allowsPhysicalActivities ??
            false;
    final latestRec =
        appState.recommendations.isNotEmpty ? appState.recommendations.first : null;
    final latestAssessment =
        appState.assessments.isNotEmpty ? appState.assessments.first : null;
    final bool isUrgentSafety = latestRec?.urgencyLevel == 'urgent_safety';

    final recommended = appState.currentRecommendedActivities;
    final recommendedIds = recommended.map((a) => a.id).toSet();
    final catalogSource = appState.wellnessActivities.isEmpty
        ? ActivityCatalog.all
        : appState.wellnessActivities;
    final otherActivities = isUrgentSafety
        ? const <WellnessActivity>[]
        : catalogSource.where((a) => !recommendedIds.contains(a.id)).toList();

    Widget buildGrid(List<WellnessActivity> list, {bool highlightRecommended = false}) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final cols = Responsive.gridColumns(context, maxMobile: 1);
          if (cols == 1) {
            return Column(
              children: list
                  .map(
                    (a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _ActivityTile(
                        activity: a,
                        locked: a.requiresMedicalClearance && !canDoPhysical,
                        isRecommended: highlightRecommended,
                      ),
                    ),
                  )
                  .toList(),
            );
          }
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: list
                .map(
                  (a) => SizedBox(
                    width: (constraints.maxWidth - (12 * (cols - 1))) / cols,
                    child: _ActivityTile(
                      activity: a,
                      locked: a.requiresMedicalClearance && !canDoPhysical,
                      isRecommended: highlightRecommended,
                    ),
                  ),
                )
                .toList(),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Wellness Activities')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!canDoPhysical && !isUrgentSafety)
                  Container(
                    padding: const EdgeInsets.all(14),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.lightLavender,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.medical_information_outlined,
                          color: AppColors.primaryPurple,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Gentle yoga and walking are paused until you update your profile with clinician clearance for physical exercise.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (isUrgentSafety)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: GradientCard(
                      borderColor: AppColors.urgentRed,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.health_and_safety_rounded,
                                  color: AppColors.urgentRed),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Safety Support Prioritized',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.urgentRed,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(latestRec!.rationale),
                          const SizedBox(height: 10),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.urgentRed,
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const EmergencySupportScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.phone_in_talk_rounded),
                            label: const Text('Open Emergency Support'),
                          ),
                        ],
                      ),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      latestAssessment != null
                          ? 'Tailored For Your Latest Reflection'
                          : 'Recommended Starting Activities',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (latestAssessment != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightLavender,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${latestAssessment.type.title} • ${latestAssessment.severityBand.label}',
                          style: const TextStyle(
                            color: AppColors.primaryPurple,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (latestRec != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    latestRec.rationale,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 10),
                buildGrid(recommended, highlightRecommended: true),
                if (otherActivities.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(
                    'Explore More Wellness Activities',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  buildGrid(otherActivities),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  final WellnessActivity activity;
  final bool locked;
  final bool isRecommended;

  const _ActivityTile({
    required this.activity,
    required this.locked,
    this.isRecommended = false,
  });

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      onTap: locked
          ? () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Requires medical clearance in Profile → Edit Profile before starting physical movement.',
                  ),
                ),
              );
            }
          : () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ActivityPlayerScreen(activity: activity),
                ),
              );
            },
      child: Opacity(
        opacity: locked ? 0.6 : 1.0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.lightLavender,
                  child: Icon(
                    locked ? Icons.lock_outline_rounded : _iconFor(activity.category),
                    color: AppColors.primaryPurple,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activity.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        isRecommended
                            ? '${activity.category.label} • ${activity.durationMinutes} min • Tailored'
                            : '${activity.category.label} • ${activity.durationMinutes} min',
                        style: const TextStyle(
                          color: AppColors.primaryPurple,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  locked ? Icons.info_outline : Icons.play_arrow_rounded,
                  color: AppColors.primaryPurple,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              activity.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(ActivityCategory cat) {
    switch (cat) {
      case ActivityCategory.breathing:
        return Icons.air_rounded;
      case ActivityCategory.meditation:
        return Icons.self_improvement_rounded;
      case ActivityCategory.yoga:
        return Icons.accessibility_new_rounded;
      case ActivityCategory.walking:
        return Icons.directions_walk_rounded;
      case ActivityCategory.relaxation:
        return Icons.spa_rounded;
      case ActivityCategory.music:
        return Icons.music_note_rounded;
      case ActivityCategory.journaling:
        return Icons.edit_note_rounded;
      case ActivityCategory.social:
        return Icons.people_outline_rounded;
      case ActivityCategory.rest:
        return Icons.bedtime_outlined;
      case ActivityCategory.professional:
        return Icons.local_hospital_outlined;
    }
  }
}
