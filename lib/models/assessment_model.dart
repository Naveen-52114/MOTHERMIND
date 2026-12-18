import '../core/constants/assessment_instruments.dart';

enum SeverityBand {
  low('low', 'Low Distress'),
  mild('mild', 'Mild Elevation — Watchful Support'),
  moderate('moderate', 'Moderate Elevation — Extra Care Suggested'),
  elevated('elevated', 'Elevated Screening Score — Professional Consultation Advised'),
  urgent('urgent', 'Urgent Safety Support Recommended');

  final String id;
  final String label;

  const SeverityBand(this.id, this.label);

  static SeverityBand fromId(String? id) {
    return SeverityBand.values.firstWhere(
      (e) => e.id == id,
      orElse: () => SeverityBand.low,
    );
  }
}

class AssessmentRecord {
  final String id;
  final String userId;
  final AssessmentType type;
  final Map<String, int> responses; // questionId -> option score
  final int totalScore;
  final int maxScore;
  final SeverityBand severityBand;
  final bool safetyTriggered;
  final List<String> safetyReasons;
  final String summaryText;
  final DateTime createdAt;

  const AssessmentRecord({
    required this.id,
    required this.userId,
    required this.type,
    required this.responses,
    required this.totalScore,
    required this.maxScore,
    required this.severityBand,
    required this.safetyTriggered,
    required this.safetyReasons,
    required this.summaryText,
    required this.createdAt,
  });

  double get normalizedRatio => maxScore == 0 ? 0 : totalScore / maxScore;

  String get dayKey =>
      '${createdAt.year.toString().padLeft(4, '0')}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'type': type.id,
        'responses': responses,
        'totalScore': totalScore,
        'maxScore': maxScore,
        'severityBand': severityBand.id,
        'safetyTriggered': safetyTriggered,
        'safetyReasons': safetyReasons,
        'summaryText': summaryText,
        'dayKey': dayKey,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AssessmentRecord.fromMap(Map<String, dynamic> map) {
    final rawResponses = map['responses'] as Map<String, dynamic>? ?? {};
    return AssessmentRecord(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      type: AssessmentType.fromId(map['type'] as String? ?? ''),
      responses: rawResponses.map((k, v) => MapEntry(k, (v as num).toInt())),
      totalScore: (map['totalScore'] as num?)?.toInt() ?? 0,
      maxScore: (map['maxScore'] as num?)?.toInt() ?? 30,
      severityBand: SeverityBand.fromId(map['severityBand'] as String?),
      safetyTriggered: map['safetyTriggered'] as bool? ?? false,
      safetyReasons: List<String>.from(map['safetyReasons'] ?? const []),
      summaryText: map['summaryText'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
