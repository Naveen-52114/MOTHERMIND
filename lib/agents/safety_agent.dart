import '../core/constants/assessment_instruments.dart';
import '../models/assessment_model.dart';

class SafetyDecision {
  final bool isUrgent;
  final bool requiresProfessionalCare;
  final List<String> reasons;

  const SafetyDecision({
    required this.isUrgent,
    required this.requiresProfessionalCare,
    required this.reasons,
  });

  static const SafetyDecision clear = SafetyDecision(
    isUrgent: false,
    requiresProfessionalCare: false,
    reasons: [],
  );
}

/// Deterministic mandatory safety gate executed prior to generating
/// any wellness recommendations or conversational replies.
class SafetyAgent {
  const SafetyAgent();

  static const List<String> _crisisKeywords = [
    'hurt myself',
    'kill myself',
    'suicide',
    'end my life',
    'self harm',
    'self-harm',
    'harm my baby',
    'hurt my baby',
    'hearing voices',
    'seeing things',
    'not safe with baby',
  ];

  SafetyDecision evaluateAssessment({
    required AssessmentType type,
    required Map<String, int> responses,
    required int totalScore,
    required int maxScore,
    List<AssessmentRecord> previousHistory = const [],
  }) {
    final reasons = <String>[];
    bool urgent = false;
    bool professionalAdvised = false;

    // 1. EPDS Item 10 (self-harm thought > 0) -> immediate escalation
    if ((responses['epds_10'] ?? 0) > 0) {
      urgent = true;
      professionalAdvised = true;
      reasons.add('Self-harm thought reported on EPDS Item 10.');
    }

    // Daily Mood unsafe-thought item: repeated/urgent thoughts -> urgent,
    // fleeting thought (1) -> advise professional/helpline support without lockout
    final dm4 = responses['dm_4'] ?? 0;
    if (dm4 >= 2) {
      urgent = true;
      professionalAdvised = true;
      reasons.add('Repeated or urgent unsafe thoughts reported.');
    } else if (dm4 == 1) {
      professionalAdvised = true;
      reasons.add('Fleeting distressing thought reported; supportive check-in advised.');
    }

    // 2. Thoughts of harming baby -> immediate escalation
    if ((responses['safety_baby'] ?? 0) > 0) {
      urgent = true;
      professionalAdvised = true;
      reasons.add('Distressing thoughts regarding baby safety reported.');
    }

    // 3. Postpartum psychosis warning signs -> urgent if occasional/frequent,
    // advise clinical check if brief/unsure (1)
    final psychosis = responses['safety_psychosis'] ?? 0;
    if (psychosis >= 2) {
      urgent = true;
      professionalAdvised = true;
      reasons.add('Possible perceptual or severe confusion warning signs reported.');
    } else if (psychosis == 1) {
      professionalAdvised = true;
      reasons.add('Unusual perceptual or confusion moments reported; medical follow-up advised.');
    }

    // 4. High EPDS score (>= 13 requires clinical consultation; without crisis items,
    // keep wellness results accessible while prioritizing professional care)
    if (type == AssessmentType.initialEpds ||
        type == AssessmentType.periodicEpds) {
      if (totalScore >= 19) {
        professionalAdvised = true;
        reasons.add('High EPDS screening score ($totalScore/30) — prompt clinician review recommended.');
      } else if (totalScore >= 13) {
        professionalAdvised = true;
        reasons.add('Elevated EPDS screening score ($totalScore/30).');
      }

      // Check sharp worsening compared with previous EPDS
      final priorEpds = previousHistory
          .where((a) =>
              a.type == AssessmentType.initialEpds ||
              a.type == AssessmentType.periodicEpds)
          .toList();
      if (priorEpds.isNotEmpty) {
        final delta = totalScore - priorEpds.first.totalScore;
        if (delta >= 6) {
          professionalAdvised = true;
          reasons.add('Significant EPDS score increase (+$delta points) since last check.');
        }
      }
    }

    return SafetyDecision(
      isUrgent: urgent,
      requiresProfessionalCare: professionalAdvised || urgent,
      reasons: reasons,
    );
  }

  SafetyDecision inspectText(String text) {
    final lowered = text.toLowerCase();
    final matched =
        _crisisKeywords.where((k) => lowered.contains(k)).toList();
    if (matched.isNotEmpty) {
      return const SafetyDecision(
        isUrgent: true,
        requiresProfessionalCare: true,
        reasons: ['Urgent safety phrase detected in user message.'],
      );
    }
    return SafetyDecision.clear;
  }
}
