import 'package:flutter_test/flutter_test.dart';
import 'package:mothermind/agents/assessment_agent.dart';
import 'package:mothermind/agents/feedback_agent.dart';
import 'package:mothermind/agents/monitoring_agent.dart';
import 'package:mothermind/agents/recommendation_agent.dart';
import 'package:mothermind/agents/safety_agent.dart';
import 'package:mothermind/core/constants/assessment_instruments.dart';
import 'package:mothermind/models/assessment_model.dart';
import 'package:mothermind/models/mood_log.dart';
import 'package:mothermind/models/user_feedback.dart';
import 'package:mothermind/models/user_profile.dart';
import 'package:mothermind/models/wellness_activity.dart';

UserProfile _syntheticProfile({
  PhysicalRecoveryStatus recovery = PhysicalRecoveryStatus.restingOnly,
  FamilySupportLevel support = FamilySupportLevel.moderate,
  bool aiConsent = false,
}) {
  final now = DateTime.now();
  return UserProfile(
    uid: 'synthetic_uid_1',
    fullName: 'Ananya Sharma',
    age: 29,
    deliveryDate: now.subtract(const Duration(days: 18)),
    deliveryType: 'Vaginal Delivery',
    preferredLanguage: 'English',
    physicalRecoveryStatus: recovery,
    emotionalBaseline: 'Tired but hopeful',
    familySupportLevel: support,
    trustedContactName: 'Priya',
    trustedContactPhone: '9876543210',
    consentAccepted: true,
    consentTimestamp: now,
    aiPersonalizationConsent: aiConsent,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  const assessmentAgent = AssessmentAgent();
  const safetyAgent = SafetyAgent();
  const recommendationAgent = RecommendationAgent();
  const monitoringAgent = MonitoringAgent();
  const feedbackAgent = FeedbackAgent();

  group('AssessmentAgent & SafetyAgent deterministic clinical rules', () {
    test('EPDS low score (0-9) maps to low severity without safety trigger', () {
      final responses = {
        for (int i = 1; i <= 10; i++) 'epds_$i': i <= 4 ? 1 : 0,
        'safety_baby': 0,
        'safety_psychosis': 0,
      };
      final record = assessmentAgent.evaluate(
        id: 'a1',
        userId: 'u1',
        type: AssessmentType.initialEpds,
        responses: responses,
        safetyAgent: safetyAgent,
      );
      expect(record.totalScore, 4);
      expect(record.maxScore, 30);
      expect(record.severityBand, SeverityBand.low);
      expect(record.safetyTriggered, isFalse);
    });

    test('EPDS >= 13 maps to elevated band and advises professional consultation', () {
      final responses = {
        for (int i = 1; i <= 9; i++) 'epds_$i': 2, // 18 total
        'epds_10': 0,
        'safety_baby': 0,
        'safety_psychosis': 0,
      };
      final record = assessmentAgent.evaluate(
        id: 'a2',
        userId: 'u1',
        type: AssessmentType.periodicEpds,
        responses: responses,
        safetyAgent: safetyAgent,
      );
      expect(record.totalScore, 18);
      expect(record.severityBand, SeverityBand.elevated);
      expect(record.safetyTriggered, isFalse);

      final safety = safetyAgent.evaluateAssessment(
        type: AssessmentType.periodicEpds,
        responses: responses,
        totalScore: record.totalScore,
        maxScore: 30,
      );
      expect(safety.requiresProfessionalCare, isTrue);
    });

    test('EPDS Item 10 > 0 triggers immediate urgent SafetyAgent override', () {
      final responses = {
        for (int i = 1; i <= 9; i++) 'epds_$i': 0,
        'epds_10': 1,
        'safety_baby': 0,
        'safety_psychosis': 0,
      };
      final record = assessmentAgent.evaluate(
        id: 'a3',
        userId: 'u1',
        type: AssessmentType.initialEpds,
        responses: responses,
        safetyAgent: safetyAgent,
      );
      expect(record.safetyTriggered, isTrue);
      expect(record.severityBand, SeverityBand.urgent);
    });

    test('Harm-to-baby or psychosis warning triggers urgent override', () {
      final babySafety = safetyAgent.evaluateAssessment(
        type: AssessmentType.initialEpds,
        responses: {'epds_10': 0, 'safety_baby': 1, 'safety_psychosis': 0},
        totalScore: 2,
        maxScore: 30,
      );
      expect(babySafety.isUrgent, isTrue);

      final psychosisSafety = safetyAgent.evaluateAssessment(
        type: AssessmentType.initialEpds,
        responses: {'epds_10': 0, 'safety_baby': 0, 'safety_psychosis': 2},
        totalScore: 2,
        maxScore: 30,
      );
      expect(psychosisSafety.isUrgent, isTrue);
    });
  });

  group('RecommendationAgent recovery gating & safety override', () {
    test('Urgent safety excludes ordinary wellness activities', () {
      final profile = _syntheticProfile(
        recovery: PhysicalRecoveryStatus.fullClearance,
      );
      final record = assessmentAgent.evaluate(
        id: 'a4',
        userId: profile.uid,
        type: AssessmentType.initialEpds,
        responses: {'epds_10': 2},
        safetyAgent: safetyAgent,
      );
      const safety = SafetyDecision(
        isUrgent: true,
        requiresProfessionalCare: true,
        reasons: ['Self-harm thought reported.'],
      );
      final rec = recommendationAgent.generate(
        recommendationId: 'r1',
        profile: profile,
        latestAssessment: record,
        safetyDecision: safety,
      );
      expect(rec.record.urgencyLevel, 'urgent_safety');
      expect(
        rec.activities.any((a) => a.category == ActivityCategory.yoga),
        isFalse,
      );
      expect(
        rec.activities.any((a) => a.category == ActivityCategory.social),
        isTrue,
      );
      expect(
        rec.activities.any((a) => a.id == 'act_professional_care'),
        isFalse,
      );
    });

    test('Resting recovery status blocks yoga and walking', () {
      final profile = _syntheticProfile(
        recovery: PhysicalRecoveryStatus.restingOnly,
      );
      final record = assessmentAgent.evaluate(
        id: 'a5',
        userId: profile.uid,
        type: AssessmentType.dailyMood,
        responses: {'dm_1': 1, 'dm_2': 1, 'dm_3': 0, 'dm_4': 0},
        safetyAgent: safetyAgent,
      );
      final rec = recommendationAgent.generate(
        recommendationId: 'r2',
        profile: profile,
        latestAssessment: record,
        safetyDecision: SafetyDecision.clear,
      );
      expect(
        rec.activities.any((a) => a.requiresMedicalClearance),
        isFalse,
      );
    });

    test('FeedbackAgent boosts highly rated categories in future recommendations', () {
      final now = DateTime.now();
      final history = [
        ActivityHistory(
          id: 'h1',
          userId: 'u1',
          activityId: 'act_journaling_release',
          activityTitle: 'Journaling',
          category: ActivityCategory.journaling,
          durationSeconds: 300,
          completed: true,
          startedAt: now,
          completedAt: now,
        ),
      ];
      final feedback = [
        UserFeedback(
          id: 'f1',
          userId: 'u1',
          activityId: 'act_journaling_release',
          historyId: 'h1',
          helpfulRating: 5,
          moodAfter: 5,
          createdAt: now,
        ),
      ];
      final weights = feedbackAgent.computeCategoryWeights(feedback, history);
      expect(weights['journaling'], greaterThan(1.2));
    });
  });

  group('MonitoringAgent & Extra Activities', () {
    test('MonitoringAgent detects concerning pattern on consecutive low mood logs', () {
      final now = DateTime.now();
      final logs = List.generate(
        3,
        (i) => MoodLog(
          id: 'm$i',
          userId: 'u1',
          moodScore: 2,
          moodLabel: 'Low',
          sleepHours: 4.5,
          createdAt: now.subtract(Duration(days: i)),
        ),
      );
      final summary = monitoringAgent.buildWeeklySummary(
        assessments: const [],
        moodLogs: logs,
        activityHistory: const [],
      );
      expect(summary.concerningChangeDetected, isTrue);
      expect(summary.averageWeeklyMood, 2.0);
    });

    test('Elevated assessment provides extra grounding & comfort activities', () {
      final profile = _syntheticProfile(
        recovery: PhysicalRecoveryStatus.restingOnly,
      );
      final record = assessmentAgent.evaluate(
        id: 'a6',
        userId: profile.uid,
        type: AssessmentType.anxiety,
        responses: {'gad_1': 3, 'gad_2': 3, 'anx_3': 2, 'anx_4': 2},
        safetyAgent: safetyAgent,
      );
      final rec = recommendationAgent.generate(
        recommendationId: 'r3',
        profile: profile,
        latestAssessment: record,
        safetyDecision: SafetyDecision.clear,
      );
      expect(rec.activities.length, 7);
      expect(rec.activities.any((a) => a.requiresMedicalClearance), isFalse);
    });

    test('AssessmentRecord and MoodLog expose yyyy-MM-dd dayKey for daily progress', () {
      final dt = DateTime(2026, 12, 18, 9, 30);
      final asmt = AssessmentRecord(
        id: 'a_day',
        userId: 'u1',
        type: AssessmentType.dailyMood,
        responses: const {'dm_1': 1},
        totalScore: 1,
        maxScore: 12,
        severityBand: SeverityBand.low,
        safetyTriggered: false,
        safetyReasons: const [],
        summaryText: 'ok',
        createdAt: dt,
      );
      final mood = MoodLog(
        id: 'm_day',
        userId: 'u1',
        moodScore: 4,
        moodLabel: 'Steady',
        createdAt: dt,
      );
      expect(asmt.dayKey, '2026-12-18');
      expect(mood.dayKey, '2026-12-18');
      expect(asmt.toMap()['dayKey'], '2026-12-18');
      expect(mood.toMap()['dayKey'], '2026-12-18');
    });

    test('High EPDS (>=19) without crisis items advises care without urgent lockout', () {
      final responses = {
        for (int i = 1; i <= 9; i++) 'epds_$i': 3, // 27 total
        'epds_10': 0,
        'safety_baby': 0,
        'safety_psychosis': 0,
      };
      final safety = safetyAgent.evaluateAssessment(
        type: AssessmentType.initialEpds,
        responses: responses,
        totalScore: 27,
        maxScore: 30,
      );
      expect(safety.isUrgent, isFalse);
      expect(safety.requiresProfessionalCare, isTrue);

      final dmFleeting = safetyAgent.evaluateAssessment(
        type: AssessmentType.dailyMood,
        responses: {'dm_1': 2, 'dm_2': 2, 'dm_3': 1, 'dm_4': 1},
        totalScore: 6,
        maxScore: 12,
      );
      expect(dmFleeting.isUrgent, isFalse);
      expect(dmFleeting.requiresProfessionalCare, isTrue);
    });

    test('Activities adapt dynamically to assessment score and responses', () {
      final profile = _syntheticProfile(
        recovery: PhysicalRecoveryStatus.fullClearance,
      );
      final lowDaily = assessmentAgent.evaluate(
        id: 'a_low',
        userId: profile.uid,
        type: AssessmentType.dailyMood,
        responses: {'dm_1': 0, 'dm_2': 0, 'dm_3': 0, 'dm_4': 0},
        safetyAgent: safetyAgent,
      );
      final exhaustedSleep = assessmentAgent.evaluate(
        id: 'a_slp',
        userId: profile.uid,
        type: AssessmentType.sleep,
        responses: {'slp_1': 3, 'slp_2': 3, 'slp_3': 3, 'slp_4': 3},
        safetyAgent: safetyAgent,
      );

      final recLow = recommendationAgent.generate(
        recommendationId: 'r_low',
        profile: profile,
        latestAssessment: lowDaily,
        safetyDecision: SafetyDecision.clear,
      );
      final recSleep = recommendationAgent.generate(
        recommendationId: 'r_slp',
        profile: profile,
        latestAssessment: exhaustedSleep,
        safetyDecision: SafetyDecision.clear,
      );

      expect(recLow.activities.length, 4);
      expect(recSleep.activities.length, 7);
      expect(
        recLow.record.activityIds,
        isNot(equals(recSleep.record.activityIds)),
      );
      expect(
        recSleep.record.activityIds.first,
        anyOf('act_rest_reset', 'act_evening_lull', 'act_breathing_478'),
      );
      expect(
        recSleep.activities.any((a) => a.id == 'act_professional_care'),
        isFalse,
      );
    });
  });
}
