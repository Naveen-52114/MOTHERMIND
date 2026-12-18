import '../models/wellness_activity.dart';
import '../models/user_feedback.dart';

/// Aggregates activity completion feedback to weight future recommendations.
class FeedbackAgent {
  const FeedbackAgent();

  /// Returns a map of categoryId -> preference weight (0.5 to 1.5).
  Map<String, double> computeCategoryWeights(
    List<UserFeedback> feedbackList,
    List<ActivityHistory> historyList,
  ) {
    if (feedbackList.isEmpty) return {};

    final activityToCategory = <String, ActivityCategory>{
      for (final h in historyList) h.activityId: h.category,
    };

    final sums = <String, double>{};
    final counts = <String, int>{};

    for (final fb in feedbackList) {
      final cat = activityToCategory[fb.activityId]?.id;
      if (cat == null) continue;
      final composite = (fb.helpfulRating + fb.moodAfter) / 2.0; // 1.0 to 5.0
      sums[cat] = (sums[cat] ?? 0) + composite;
      counts[cat] = (counts[cat] ?? 0) + 1;
    }

    final weights = <String, double>{};
    sums.forEach((cat, total) {
      final avg = total / (counts[cat] ?? 1);
      // Map [1..5] -> [0.6..1.4]
      weights[cat] = 0.6 + ((avg - 1.0) / 4.0) * 0.8;
    });
    return weights;
  }
}
