import '../core/constants/activity_catalog.dart';
import '../core/constants/assessment_instruments.dart';
import '../models/assessment_model.dart';
import '../models/recommendation_model.dart';
import '../models/user_feedback.dart';
import '../models/user_profile.dart';
import '../models/wellness_activity.dart';
import 'feedback_agent.dart';
import 'safety_agent.dart';

class RecommendationResult {
  final RecommendationRecord record;
  final List<WellnessActivity> activities;
  final SafetyDecision safetyDecision;

  const RecommendationResult({
    required this.record,
    required this.activities,
    required this.safetyDecision,
  });
}

/// Deterministic rule-based recommendation engine.
/// Always respects SafetyAgent overrides and postpartum medical recovery gating,
/// and provides extra tailored activities based on assessment type and severity.
class RecommendationAgent {
  const RecommendationAgent();

  RecommendationResult generate({
    required String recommendationId,
    required UserProfile profile,
    required AssessmentRecord latestAssessment,
    required SafetyDecision safetyDecision,
    List<AssessmentRecord> previousHistory = const [],
    List<UserFeedback> feedbackList = const [],
    List<ActivityHistory> activityHistory = const [],
    FeedbackAgent feedbackAgent = const FeedbackAgent(),
  }) {
    // MANDATORY SAFETY GATE: If urgent safety signs exist, do NOT serve ordinary activities.
    if (safetyDecision.isUrgent || latestAssessment.safetyTriggered) {
      final urgentActivities = [
        ActivityCatalog.byId('act_social_reachout'),
      ];
      return RecommendationResult(
        safetyDecision: safetyDecision,
        activities: urgentActivities,
        record: RecommendationRecord(
          id: recommendationId,
          userId: profile.uid,
          assessmentId: latestAssessment.id,
          activityIds: urgentActivities.map((a) => a.id).toList(),
          titles: urgentActivities.map((a) => a.title).toList(),
          rationale:
              'Safety signals were identified. Please prioritize immediate contact with Tele-MANAS (14416), Emergency (112), or a trusted support person instead of routine wellness exercises.',
          urgencyLevel: 'urgent_safety',
          requiresProfessionalSupport: true,
          source: 'rule_engine',
          createdAt: DateTime.now(),
        ),
      );
    }

    final weights =
        feedbackAgent.computeCategoryWeights(feedbackList, activityHistory);
    final bool canDoPhysical =
        profile.physicalRecoveryStatus.allowsPhysicalActivities;
    final responses = latestAssessment.responses;
    final band = latestAssessment.severityBand;

    // Score candidate activities deterministically based on assessment type,
    // severity band, individual item responses, and medical recovery status.
    final scores = <String, double>{
      for (final a in ActivityCatalog.all) a.id: 1.0,
    };

    void boost(String id, double delta) {
      if (scores.containsKey(id)) {
        scores[id] = scores[id]! + delta;
      }
    }

    // Medical clearance gate: exclude yoga & walking if not cleared
    if (!canDoPhysical) {
      scores.remove('act_yoga_gentle');
      scores.remove('act_posture_stretch');
      scores.remove('act_walking_sunlight');
    }

    // Base profile by severity so low-distress check-ins look visibly different
    // from moderate/elevated check-ins even within the same assessment type.
    if (band == SeverityBand.low) {
      boost('act_gratitude_note', 2.6);
      boost('act_music_lull', 2.1);
      boost('act_meditation_compassion', 1.9);
      boost('act_hydration_rest', 1.7);
      if (canDoPhysical) {
        boost('act_walking_sunlight', 2.5);
        boost('act_yoga_gentle', 2.0);
      }
    } else {
      boost('act_breathing_478', 1.8);
      boost('act_grounding_5senses', 1.7);
      boost('act_warm_compress', 1.4);
      boost('act_rest_reset', 1.4);
    }

    switch (latestAssessment.type) {
      case AssessmentType.sleep:
        boost('act_rest_reset', 2.6 + (responses['slp_1'] ?? 0) * 0.6);
        boost('act_evening_lull', 2.3 + (responses['slp_3'] ?? 0) * 0.5);
        boost('act_music_lull', 1.9);
        if ((responses['slp_2'] ?? 0) >= 2) {
          boost('act_breathing_478', 2.4);
          boost('act_journaling_release', 2.1);
        }
        if ((responses['slp_4'] ?? 0) >= 2) {
          boost('act_social_reachout', 2.5);
        }
        break;
      case AssessmentType.anxiety:
      case AssessmentType.stress:
        final worryLoad = (responses['gad_1'] ?? 0) +
            (responses['gad_2'] ?? 0) +
            (responses['pss_1'] ?? 0) +
            (responses['pss_4'] ?? 0);
        boost('act_breathing_478', 2.4 + worryLoad * 0.25);
        boost('act_grounding_5senses', 2.2 + (responses['anx_3'] ?? 0) * 0.6);
        boost('act_breathing_box', 2.0 + (responses['pss_2'] ?? 0) * 0.4);
        if ((responses['anx_4'] ?? 0) >= 1 || (responses['pss_4'] ?? 0) >= 2) {
          boost('act_relaxation_pmr', 2.4);
          boost('act_warm_compress', 2.0);
        }
        break;
      case AssessmentType.socialSupport:
        final isolation = (responses['soc_1'] ?? 0) + (responses['soc_2'] ?? 0);
        boost('act_social_reachout', 3.0 + isolation * 0.5);
        boost('act_journaling_release', 2.2 + (responses['soc_3'] ?? 0) * 0.5);
        boost('act_meditation_compassion', 1.8);
        boost('act_gratitude_note', 1.6);
        break;
      case AssessmentType.emotionalWellbeing:
      case AssessmentType.dailyMood:
        final moodLow = (responses['dm_1'] ?? 0) + (responses['ew_4'] ?? 0);
        final energyLow = (responses['dm_2'] ?? 0) + (responses['ew_3'] ?? 0);
        final supportLow = responses['dm_3'] ?? 0;
        if (moodLow >= 2) {
          boost('act_meditation_compassion', 2.6);
          boost('act_journaling_release', 2.5);
          boost('act_breathing_box', 2.1);
        }
        if (energyLow >= 2) {
          boost('act_hydration_rest', 2.8);
          boost('act_rest_reset', 2.6);
          boost('act_warm_compress', 2.2);
          boost('act_music_lull', 2.0);
          if (canDoPhysical) {
            boost('act_walking_sunlight', -1.2);
            boost('act_yoga_gentle', -1.0);
          }
        }
        if (supportLow >= 2) {
          boost('act_social_reachout', 2.9);
        }
        if (moodLow == 0 && energyLow == 0) {
          boost('act_gratitude_note', 2.4);
          if (canDoPhysical) boost('act_posture_stretch', 1.8);
        }
        break;
      case AssessmentType.initialEpds:
      case AssessmentType.periodicEpds:
        final anx = (responses['epds_4'] ?? 0) + (responses['epds_5'] ?? 0);
        final sleepDiff = responses['epds_7'] ?? 0;
        final sadness = (responses['epds_8'] ?? 0) + (responses['epds_9'] ?? 0);
        final guiltOverwhelm =
            (responses['epds_3'] ?? 0) + (responses['epds_6'] ?? 0);
        if (anx >= 2) {
          boost('act_breathing_478', 2.5);
          boost('act_grounding_5senses', 2.3);
        }
        if (sleepDiff >= 2) {
          boost('act_rest_reset', 2.6);
          boost('act_evening_lull', 2.2);
        }
        if (sadness >= 2) {
          boost('act_meditation_compassion', 2.5);
          boost('act_social_reachout', 2.4);
          boost('act_journaling_release', 2.0);
        }
        if (guiltOverwhelm >= 2) {
          boost('act_gratitude_note', 2.1);
          boost('act_hydration_rest', 2.0);
        }
        break;
    }

    // Extra supportive activities when assessment shows mild, moderate, or elevated strain
    final bool needsExtraCare = band != SeverityBand.low;
    if (band == SeverityBand.moderate || band == SeverityBand.elevated) {
      boost('act_grounding_5senses', 1.1);
      boost('act_warm_compress', 1.0);
      boost('act_hydration_rest', 0.9);
    }

    // Detect worsening trend against most recent same-type assessment
    final priorSameType = previousHistory
        .where((a) => a.type == latestAssessment.type && a.id != latestAssessment.id)
        .toList();
    final bool scoreWorsened = priorSameType.isNotEmpty &&
        (latestAssessment.totalScore - priorSameType.first.totalScore) >= 3;
    if (scoreWorsened) {
      boost('act_grounding_5senses', 1.0);
      boost('act_social_reachout', 1.0);
    }

    // Boost social support if family support is limited or none
    if (profile.familySupportLevel == FamilySupportLevel.limited ||
        profile.familySupportLevel == FamilySupportLevel.none) {
      boost('act_social_reachout', 1.4);
    }

    // Elevated distress boosts grounding, rest, and trusted social support
    if (band == SeverityBand.elevated ||
        safetyDecision.requiresProfessionalCare) {
      boost('act_social_reachout', 1.8);
      boost('act_grounding_5senses', 1.5);
      boost('act_rest_reset', 1.3);
    }

    // Apply feedback-driven preference weights
    for (final act in ActivityCatalog.all) {
      if (!scores.containsKey(act.id)) continue;
      final w = weights[act.category.id] ?? 1.0;
      scores[act.id] = scores[act.id]! * w;
    }

    final sortedIds = scores.keys.toList()
      ..sort((a, b) => scores[b]!.compareTo(scores[a]!));

    final int targetCount = switch (band) {
      SeverityBand.low => 4,
      SeverityBand.mild => 5,
      SeverityBand.moderate => 6,
      SeverityBand.elevated => 7,
      SeverityBand.urgent => 2,
    };
    final selected =
        sortedIds.take(targetCount).map(ActivityCatalog.byId).toList();

    final recoveryNote = canDoPhysical
        ? 'Gentle physical activities are included based on your cleared recovery status.'
        : 'Physical yoga and walking are paused to honor your current postpartum rest status.';

    final extraNote = needsExtraCare
        ? ' Includes extra grounding and comfort activities matched to your recent result.'
        : ' Focused on gentle daily maintenance matched to your steady score.';

    final trendNote = scoreWorsened
        ? ' Extra calming support was added because your score increased since your last check-in.'
        : '';

    final rationale =
        'Personalized from your ${latestAssessment.type.title} (${band.label}, ${latestAssessment.totalScore}/${latestAssessment.maxScore}). $recoveryNote$extraNote$trendNote';

    return RecommendationResult(
      safetyDecision: safetyDecision,
      activities: selected,
      record: RecommendationRecord(
        id: recommendationId,
        userId: profile.uid,
        assessmentId: latestAssessment.id,
        activityIds: selected.map((a) => a.id).toList(),
        titles: selected.map((a) => a.title).toList(),
        rationale: rationale,
        urgencyLevel: safetyDecision.requiresProfessionalCare
            ? 'professional_advised'
            : 'normal',
        requiresProfessionalSupport: safetyDecision.requiresProfessionalCare,
        source: 'rule_engine',
        createdAt: DateTime.now(),
      ),
    );
  }
}
