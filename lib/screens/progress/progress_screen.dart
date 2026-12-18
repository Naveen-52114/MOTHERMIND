import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/assessment_model.dart';
import '../../models/mood_log.dart';
import '../../models/wellness_activity.dart';
import '../../state/app_state.dart';
import '../../widgets/disclaimer_banner.dart';
import '../../widgets/empty_state_view.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/trend_charts.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  String _formatDayHeading(String dayKey) {
    final parsed = DateTime.tryParse(dayKey);
    if (parsed == null) return dayKey;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(parsed.year, parsed.month, parsed.day);
    final diff = today.difference(target).inDays;
    final dateStr = DateFormat('dd MMM yyyy').format(parsed);
    if (diff == 0) return 'Today • $dateStr';
    if (diff == 1) return 'Yesterday • $dateStr';
    return '${DateFormat('EEEE').format(parsed)} • $dateStr';
  }

  String _dayKeyForDate(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final monitoring = appState.monitoringSummary;

    // Build day-wise grouped map across assessments, moods, and activities
    final dayKeys = <String>{};
    final assessmentsByDay = <String, List<AssessmentRecord>>{};
    final moodsByDay = <String, List<MoodLog>>{};
    final activitiesByDay = <String, List<ActivityHistory>>{};

    for (final a in appState.assessments) {
      dayKeys.add(a.dayKey);
      assessmentsByDay.putIfAbsent(a.dayKey, () => []).add(a);
    }
    for (final m in appState.moodLogs) {
      dayKeys.add(m.dayKey);
      moodsByDay.putIfAbsent(m.dayKey, () => []).add(m);
    }
    for (final act in appState.activityHistory) {
      final key = _dayKeyForDate(act.completedAt);
      dayKeys.add(key);
      activitiesByDay.putIfAbsent(key, () => []).add(act);
    }
    final sortedDays = dayKeys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(title: const Text('Progress & Emotional Trends')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const DisclaimerBanner(
                  text:
                      'Changes in self-reported mood and screening scores reflect personal check-ins over time, not confirmed clinical recovery.',
                ),
                const SizedBox(height: 16),
                GradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Weekly Well-Being Summary',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(monitoring.trendMessage),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          _StatChip(
                            label: 'Avg Weekly Mood',
                            value: monitoring.averageWeeklyMood != null
                                ? '${monitoring.averageWeeklyMood!.toStringAsFixed(1)} / 5'
                                : '—',
                          ),
                          _StatChip(
                            label: 'Avg Sleep',
                            value: monitoring.averageSleepHours != null
                                ? '${monitoring.averageSleepHours!.toStringAsFixed(1)} hrs'
                                : '—',
                          ),
                          _StatChip(
                            label: 'Weekly Activities',
                            value: '${monitoring.weeklyCompletedActivities}',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily & Weekly Mood & Sleep Trends',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Solid line: Mood (1–5) • Dashed line: Sleep scale',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      MoodSleepTrendChart(logs: appState.moodLogs),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly & Periodic Assessment History',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      AssessmentHistoryChart(records: appState.assessments),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Day-Wise Assessment & Mood Log',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (sortedDays.isEmpty)
                  const EmptyStateView(
                    icon: Icons.calendar_today_outlined,
                    title: 'No daily records yet',
                    subtitle:
                        'Your daily moods, assessments, and completed activities will appear grouped day by day.',
                  )
                else
                  ...sortedDays.take(14).map((dayKey) {
                    final dayAssessments = assessmentsByDay[dayKey] ?? const [];
                    final dayMoods = moodsByDay[dayKey] ?? const [];
                    final dayActivities = activitiesByDay[dayKey] ?? const [];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GradientCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatDayHeading(dayKey),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(color: AppColors.primaryPurple),
                            ),
                            if (dayMoods.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: dayMoods.map((m) {
                                  return Chip(
                                    avatar: const Icon(
                                      Icons.mood_rounded,
                                      size: 16,
                                      color: AppColors.primaryPurple,
                                    ),
                                    label: Text(
                                      '${m.moodLabel} (${m.moodScore}/5 • ${m.sleepHours.toStringAsFixed(1)}h sleep)',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    backgroundColor: AppColors.lightLavender,
                                  );
                                }).toList(),
                              ),
                            ],
                            if (dayAssessments.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              ...dayAssessments.map(
                                (a) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.assignment_turned_in_outlined,
                                        size: 18,
                                        color: AppColors.secondaryViolet,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${a.type.title}: ${a.totalScore}/${a.maxScore} (${a.severityBand.label})',
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (dayActivities.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Activities completed: ${dayActivities.map((e) => e.activityTitle).join(', ')}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),
                Text(
                  'Completed Activities & Feedback',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (appState.activityHistory.isEmpty)
                  const EmptyStateView(
                    icon: Icons.spa_outlined,
                    title: 'No completed activities yet',
                    subtitle:
                        'Completed breathing, meditation, journaling, or social activities will appear here.',
                  )
                else
                  ...appState.activityHistory.take(10).map((h) {
                    final fb = appState.feedbackList.where(
                      (f) => f.historyId == h.id,
                    );
                    final rating =
                        fb.isNotEmpty ? fb.first.helpfulRating : null;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GradientCard(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: AppColors.successCalm,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    h.activityTitle,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    '${DateFormat('dd MMM, h:mm a').format(h.completedAt)} • ${(h.durationSeconds / 60).ceil()} min',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            if (rating != null)
                              Chip(
                                label: Text('★ $rating/5'),
                                backgroundColor: AppColors.lightLavender,
                              ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 16),
                Text(
                  'Previous Recommendations',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (appState.recommendations.isEmpty)
                  const EmptyStateView(
                    icon: Icons.recommend_outlined,
                    title: 'No recommendation history yet',
                    subtitle:
                        'Complete a reflection to store personalized activity recommendations.',
                  )
                else
                  ...appState.recommendations.take(5).map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: GradientCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  DateFormat('dd MMM yyyy, h:mm a')
                                      .format(r.createdAt),
                                  style: const TextStyle(
                                    color: AppColors.primaryPurple,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(r.rationale),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: r.titles
                                      .map(
                                        (t) => Chip(
                                          label: Text(
                                            t,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                      )
                                      .toList(),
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

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.lightLavender.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryPurple,
            ),
          ),
        ],
      ),
    );
  }
}
