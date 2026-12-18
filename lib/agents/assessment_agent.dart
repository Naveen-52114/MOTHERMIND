import '../core/constants/assessment_instruments.dart';
import '../models/assessment_model.dart';
import 'safety_agent.dart';

/// Deterministic clinical-instrument scoring agent.
/// Never produces a medical diagnosis; always applies validated rules.
class AssessmentAgent {
  const AssessmentAgent();

  AssessmentRecord evaluate({
    required String id,
    required String userId,
    required AssessmentType type,
    required Map<String, int> responses,
    required SafetyAgent safetyAgent,
    List<AssessmentRecord> previousHistory = const [],
  }) {
    final questions = AssessmentInstruments.questionsFor(type);

    int totalScore = 0;
    int maxScore = 0;

    for (final q in questions) {
      // Keep EPDS primary score strictly on the validated 10 EPDS items (0-30).
      if ((type == AssessmentType.initialEpds ||
              type == AssessmentType.periodicEpds) &&
          (q.id == 'safety_baby' || q.id == 'safety_psychosis')) {
        continue;
      }
      totalScore += responses[q.id] ?? 0;
      final qMax = q.options.fold<int>(
        0,
        (prev, opt) => opt.score > prev ? opt.score : prev,
      );
      maxScore += qMax;
    }

    final safety = safetyAgent.evaluateAssessment(
      type: type,
      responses: responses,
      totalScore: totalScore,
      maxScore: maxScore,
      previousHistory: previousHistory,
    );

    final band = _classifySeverity(
      type: type,
      totalScore: totalScore,
      maxScore: maxScore,
      safetyTriggered: safety.isUrgent,
      responses: responses,
    );

    final summary = _buildSummary(
      type: type,
      totalScore: totalScore,
      maxScore: maxScore,
      band: band,
      safetyTriggered: safety.isUrgent,
    );

    return AssessmentRecord(
      id: id,
      userId: userId,
      type: type,
      responses: responses,
      totalScore: totalScore,
      maxScore: maxScore,
      severityBand: band,
      safetyTriggered: safety.isUrgent,
      safetyReasons: safety.reasons,
      summaryText: summary,
      createdAt: DateTime.now(),
    );
  }

  SeverityBand _classifySeverity({
    required AssessmentType type,
    required int totalScore,
    required int maxScore,
    required bool safetyTriggered,
    required Map<String, int> responses,
  }) {
    if (safetyTriggered) return SeverityBand.urgent;

    switch (type) {
      case AssessmentType.initialEpds:
      case AssessmentType.periodicEpds:
        // Validated Cox et al. (1987) EPDS screening thresholds:
        // >=13: elevated screening score warranting clinical follow-up
        // 10-12: mild/possible elevation requiring supportive follow-up
        // 0-9: low distress
        if (totalScore >= 13) return SeverityBand.elevated;
        if (totalScore >= 10) return SeverityBand.mild;
        return SeverityBand.low;

      case AssessmentType.anxiety:
        // GAD-2 is first two items (cutoff >= 3 out of 6)
        final gad2Score = (responses['gad_1'] ?? 0) + (responses['gad_2'] ?? 0);
        if (gad2Score >= 4 || totalScore >= 9) return SeverityBand.elevated;
        if (gad2Score >= 3 || totalScore >= 6) return SeverityBand.moderate;
        if (totalScore >= 3) return SeverityBand.mild;
        return SeverityBand.low;

      case AssessmentType.stress:
        // PSS-4 range 0-16
        if (totalScore >= 11) return SeverityBand.elevated;
        if (totalScore >= 7) return SeverityBand.moderate;
        if (totalScore >= 4) return SeverityBand.mild;
        return SeverityBand.low;

      case AssessmentType.dailyMood:
      case AssessmentType.sleep:
      case AssessmentType.emotionalWellbeing:
      case AssessmentType.socialSupport:
        final ratio = maxScore == 0 ? 0.0 : totalScore / maxScore;
        if (ratio >= 0.70) return SeverityBand.elevated;
        if (ratio >= 0.48) return SeverityBand.moderate;
        if (ratio >= 0.25) return SeverityBand.mild;
        return SeverityBand.low;
    }
  }

  String _buildSummary({
    required AssessmentType type,
    required int totalScore,
    required int maxScore,
    required SeverityBand band,
    required bool safetyTriggered,
  }) {
    if (safetyTriggered) {
      return 'Your responses include important safety signals. Please connect with a healthcare professional, Tele-MANAS (14416), or emergency services (112) right away. You deserve immediate care.';
    }

    final scoreLabel = '${type.title}: $totalScore / $maxScore';
    switch (band) {
      case SeverityBand.low:
        return '$scoreLabel — Low distress on this self-reflection. Keep nurturing gentle rest and daily check-ins. (Not a medical diagnosis.)';
      case SeverityBand.mild:
        return '$scoreLabel — Mild emotional load noticed. Calming routines, rest support, and sharing with someone you trust can help. (Not a medical diagnosis.)';
      case SeverityBand.moderate:
        return '$scoreLabel — Moderate strain on this check-in. Consider slowing down, asking family for practical help, and repeating a check-in soon. (Not a medical diagnosis.)';
      case SeverityBand.elevated:
        return '$scoreLabel — Elevated screening score. We encourage scheduling a supportive check-in with your OB-GYN, doctor, or mental health professional alongside gentle grounding. (Not a medical diagnosis.)';
      case SeverityBand.urgent:
        return 'Urgent safety support recommended right away.';
    }
  }
}
