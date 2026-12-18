import '../core/constants/assessment_instruments.dart';
import '../models/assessment_model.dart';
import '../models/mood_log.dart';
import '../models/wellness_activity.dart';

class MonitoringSummary {
  final double? averageWeeklyMood;
  final double? averageSleepHours;
  final int weeklyCompletedActivities;
  final String trendMessage;
  final bool concerningChangeDetected;
  final bool reassessmentDue;

  const MonitoringSummary({
    this.averageWeeklyMood,
    this.averageSleepHours,
    required this.weeklyCompletedActivities,
    required this.trendMessage,
    required this.concerningChangeDetected,
    required this.reassessmentDue,
  });
}

/// Tracks longitudinal self-reported emotional trends without claiming
/// clinical monitoring or continuous practitioner surveillance.
class MonitoringAgent {
  const MonitoringAgent();

  MonitoringSummary buildWeeklySummary({
    required List<AssessmentRecord> assessments,
    required List<MoodLog> moodLogs,
    required List<ActivityHistory> activityHistory,
    int reassessmentIntervalDays = 7,
  }) {
    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));

    final recentMoods =
        moodLogs.where((m) => m.createdAt.isAfter(weekAgo)).toList();
    final avgMood = recentMoods.isEmpty
        ? null
        : recentMoods.map((m) => m.moodScore).reduce((a, b) => a + b) /
            recentMoods.length;

    final avgSleep = recentMoods.isEmpty
        ? null
        : recentMoods.map((m) => m.sleepHours).reduce((a, b) => a + b) /
            recentMoods.length;

    final weeklyActivities = activityHistory
        .where((h) => h.completed && h.completedAt.isAfter(weekAgo))
        .length;

    bool concerning = false;
    String trendMsg = 'Log daily mood check-ins to view weekly emotional patterns.';

    // Check mood pattern
    if (recentMoods.length >= 3) {
      final lowDays = recentMoods.where((m) => m.moodScore <= 2).length;
      if (lowDays >= 3) {
        concerning = true;
        trendMsg =
            'Several low-mood check-ins appeared this week. Consider reaching out to a trusted loved one or your healthcare provider.';
      } else if ((avgMood ?? 0) >= 3.8) {
        trendMsg =
            'Your self-reported mood has been steady to bright this week. Keep pacing rest and small supportive habits.';
      } else {
        trendMsg =
            'Your mood has fluctuated gently this week. Short breathing pauses and shared rest can help.';
      }
    }

    // Compare last two EPDS assessments if available
    final epdsList = assessments
        .where((a) =>
            a.type == AssessmentType.initialEpds ||
            a.type == AssessmentType.periodicEpds)
        .toList();
    if (epdsList.length >= 2) {
      final latest = epdsList[0];
      final previous = epdsList[1];
      final delta = latest.totalScore - previous.totalScore;
      if (delta >= 4 || latest.safetyTriggered) {
        concerning = true;
        trendMsg =
            'Your latest screening score increased by $delta points compared with your previous reflection. Sharing this update with a clinician is recommended.';
      }
    }

    bool reassessmentDue = true;
    if (epdsList.isNotEmpty) {
      final daysSince = now.difference(epdsList.first.createdAt).inDays;
      reassessmentDue = daysSince >= reassessmentIntervalDays;
    }

    return MonitoringSummary(
      averageWeeklyMood: avgMood,
      averageSleepHours: avgSleep,
      weeklyCompletedActivities: weeklyActivities,
      trendMessage: trendMsg,
      concerningChangeDetected: concerning,
      reassessmentDue: reassessmentDue,
    );
  }
}
