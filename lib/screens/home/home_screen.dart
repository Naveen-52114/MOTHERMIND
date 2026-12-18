import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants/assessment_instruments.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/wellness_activity.dart';
import '../../state/app_state.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/mood_selector.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/trend_charts.dart';
import '../activities/activity_player_screen.dart';
import '../assessment/assessment_runner_screen.dart';
import '../emergency/emergency_support_screen.dart';
import '../notifications/notification_settings_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  void _openActivity(BuildContext context, WellnessActivity activity) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActivityPlayerScreen(activity: activity),
      ),
    );
  }

  Future<void> _openDetailedMoodDialog(
    BuildContext context,
    AppState appState,
    int initialMoodScore,
    String initialLabel,
  ) async {
    double sleepHours = appState.moodLogs.isNotEmpty
        ? appState.moodLogs.first.sleepHours
        : 6.0;
    int energy = appState.moodLogs.isNotEmpty
        ? appState.moodLogs.first.energyLevel
        : 3;
    int moodScore = initialMoodScore;
    String moodLabel = initialLabel;
    final noteCtrl = TextEditingController();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Log Today\'s Mood & Rest',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                MoodSelector(
                  selectedScore: moodScore,
                  onSelected: (opt) => setModalState(() {
                    moodScore = opt.score;
                    moodLabel = opt.label;
                  }),
                ),
                const SizedBox(height: 14),
                Text('Sleep in last 24h: ${sleepHours.toStringAsFixed(1)} hrs'),
                Slider(
                  value: sleepHours,
                  min: 0,
                  max: 12,
                  divisions: 24,
                  activeColor: AppColors.primaryPurple,
                  onChanged: (v) => setModalState(() => sleepHours = v),
                ),
                Text('Energy Level: $energy / 5'),
                Slider(
                  value: energy.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  activeColor: AppColors.secondaryViolet,
                  onChanged: (v) => setModalState(() => energy = v.round()),
                ),
                TextField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'How are you feeling? (Optional note)',
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text('Save Mood Entry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      await appState.logQuickMood(
        moodScore: moodScore,
        moodLabel: moodLabel,
        energyLevel: energy,
        sleepHours: sleepHours,
        note: noteCtrl.text.trim(),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved today\'s mood: $moodLabel')),
        );
      }
    }
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final profile = appState.profile;
    final firstName = (profile?.fullName ?? appState.currentDisplayName ?? 'Mother')
        .split(' ')
        .first;
    final latestMood = appState.moodLogs.isNotEmpty ? appState.moodLogs.first : null;
    final latestAssessment =
        appState.assessments.isNotEmpty ? appState.assessments.first : null;
    final latestRec = appState.recommendations.isNotEmpty
        ? appState.recommendations.first
        : null;
    final recommendedActivities = appState.currentRecommendedActivities;
    final monitoring = appState.monitoringSummary;
    final prefs = appState.preferences;

    final completedToday = appState.activityHistory.where((h) {
      final now = DateTime.now();
      return h.completedAt.year == now.year &&
          h.completedAt.month == now.month &&
          h.completedAt.day == now.day;
    }).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MOTHERMIND',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.6),
        ),
        actions: [
          IconButton(
            tooltip: 'Emergency Support',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const EmergencySupportScreen(),
                ),
              );
            },
            icon: const Icon(
              Icons.health_and_safety_rounded,
              color: AppColors.urgentRed,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: appState.loadUserData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: ResponsiveContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  OfflineBanner(isOnline: appState.isOnline),
                  // Refined Hero Welcome Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color:
                              AppColors.primaryPurple.withValues(alpha: 0.18),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (profile != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Postpartum Day ${profile.postpartumDays} • ${profile.physicalRecoveryStatus.label}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        Text(
                          'Welcome, $firstName',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your calm daily check-in and tailored postpartum care.',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.primaryPurple,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const AssessmentRunnerScreen(
                                        type: AssessmentType.dailyMood,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(
                                  Icons.favorite_outline_rounded,
                                  size: 18,
                                ),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Daily Check-In'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: () => onNavigateTab(1),
                                icon: const Icon(
                                  Icons.assignment_outlined,
                                  size: 18,
                                ),
                                label: const FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('All Screenings'),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _HeroStatPill(
                              label: 'Mood',
                              value: latestMood?.moodLabel ?? 'Tap below',
                            ),
                            _HeroStatPill(
                              label: 'Done Today',
                              value: '$completedToday',
                            ),
                            _HeroStatPill(
                              label: 'This Week',
                              value: '${monitoring.weeklyCompletedActivities}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Today's Mood Card
                  GradientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Today\'s Mood',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (latestMood != null) ...[
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  '${latestMood.moodLabel} (${DateFormat('h:mm a').format(latestMood.createdAt)})',
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                    color: AppColors.primaryPurple,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 10),
                        MoodSelector(
                          selectedScore: latestMood?.moodScore,
                          onSelected: (opt) async {
                            await appState.logQuickMood(
                              moodScore: opt.score,
                              moodLabel: opt.label,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Logged mood: ${opt.label}'),
                                ),
                              );
                            }
                          },
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => _openDetailedMoodDialog(
                              context,
                              appState,
                              latestMood?.moodScore ?? 4,
                              latestMood?.moodLabel ?? 'Steady',
                            ),
                            icon: const Icon(Icons.bedtime_outlined, size: 18),
                            label: const Text('Add Sleep Hours & Note'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Current Wellness Recommendations & Urgent Banner
                  GradientCard(
                    borderColor: latestRec?.requiresProfessionalSupport == true
                        ? AppColors.urgentRed
                        : AppColors.borderSoft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              latestRec?.requiresProfessionalSupport == true
                                  ? Icons.warning_amber_rounded
                                  : Icons.auto_awesome_rounded,
                              color:
                                  latestRec?.requiresProfessionalSupport == true
                                      ? AppColors.urgentRed
                                      : AppColors.primaryPurple,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Current Wellness Recommendations',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        if (latestAssessment != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.lightLavender,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${latestAssessment.type.title} • ${latestAssessment.severityBand.label}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          latestRec?.rationale ??
                              'Complete a quick assessment to tailor gentle activities to how you feel today.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        ...recommendedActivities.map(
                          (act) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              tileColor: AppColors.background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              leading: CircleAvatar(
                                backgroundColor: AppColors.lightLavender,
                                child: const Icon(
                                  Icons.spa_rounded,
                                  color: AppColors.primaryPurple,
                                ),
                              ),
                              title: Text(
                                act.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${act.category.label} • ${act.durationMinutes} min',
                              ),
                              trailing: const Icon(
                                Icons.play_circle_outline_rounded,
                                color: AppColors.primaryPurple,
                              ),
                              onTap: () => _openActivity(context, act),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Status + Upcoming Reminders responsive row/column
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 600;
                      final activityStatusCard = GradientCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Activity Completion',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$completedToday completed today',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(color: AppColors.primaryPurple),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${monitoring.weeklyCompletedActivities} completed this week',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton(
                              onPressed: () => onNavigateTab(2),
                              child: const Text('Explore Activities'),
                            ),
                          ],
                        ),
                      );

                      final remindersCard = GradientCard(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const NotificationSettingsScreen(),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upcoming Reminders',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              prefs?.notificationsEnabled == true
                                  ? 'Daily Check-In at ${prefs!.dailyAssessmentHour.toString().padLeft(2, '0')}:${prefs.dailyAssessmentMinute.toString().padLeft(2, '0')}'
                                  : 'Reminders currently paused',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryPurple,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              monitoring.reassessmentDue
                                  ? 'Periodic well-being reflection is due when ready.'
                                  : 'Next periodic screening in ${prefs?.reassessmentIntervalDays ?? 7} days.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Tap to customize reminders →',
                              style: TextStyle(
                                color: AppColors.primaryPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );

                      if (isWide) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: activityStatusCard),
                            const SizedBox(width: 14),
                            Expanded(child: remindersCard),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          activityStatusCard,
                          const SizedBox(height: 14),
                          remindersCard,
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),

                  // Mental Well-Being Trends
                  GradientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Mental Well-Being Trends',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            const SizedBox(width: 8),
                            TextButton(
                              onPressed: () => onNavigateTab(3),
                              child: const Text('Full Progress'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          monitoring.trendMessage,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        if (appState.moodLogs.isEmpty)
                          const EmptyStateView(
                            icon: Icons.show_chart_rounded,
                            title: 'No trend data yet',
                            subtitle:
                                'Tap a mood above or complete today\'s check-in to start tracking gentle patterns.',
                          )
                        else
                          MoodSleepTrendChart(logs: appState.moodLogs),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Professional & Emergency Support Options
                  GradientCard(
                    borderColor: AppColors.urgentRed.withValues(alpha: 0.35),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Professional & Emergency Support',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tele-MANAS: 14416 • Emergency: 112 • Reach out anytime you need clinical or urgent support.',
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.urgentRed,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    const EmergencySupportScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.phone_in_talk_rounded),
                          label: const Text('Emergency Support'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const DisclaimerBanner(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStatPill({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
