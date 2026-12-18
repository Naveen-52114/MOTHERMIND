class RecommendationRecord {
  final String id;
  final String userId;
  final String assessmentId;
  final List<String> activityIds;
  final List<String> titles;
  final String rationale;
  final String urgencyLevel; // 'normal' | 'supportive' | 'professional_advised' | 'urgent_safety'
  final bool requiresProfessionalSupport;
  final String source; // 'rule_engine' | 'rule_engine_plus_gemini'
  final DateTime createdAt;

  const RecommendationRecord({
    required this.id,
    required this.userId,
    required this.assessmentId,
    required this.activityIds,
    required this.titles,
    required this.rationale,
    required this.urgencyLevel,
    required this.requiresProfessionalSupport,
    this.source = 'rule_engine',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'assessmentId': assessmentId,
        'activityIds': activityIds,
        'titles': titles,
        'rationale': rationale,
        'urgencyLevel': urgencyLevel,
        'requiresProfessionalSupport': requiresProfessionalSupport,
        'source': source,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RecommendationRecord.fromMap(Map<String, dynamic> map) {
    return RecommendationRecord(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      assessmentId: map['assessmentId'] as String? ?? '',
      activityIds: List<String>.from(map['activityIds'] ?? const []),
      titles: List<String>.from(map['titles'] ?? const []),
      rationale: map['rationale'] as String? ?? '',
      urgencyLevel: map['urgencyLevel'] as String? ?? 'normal',
      requiresProfessionalSupport:
          map['requiresProfessionalSupport'] as bool? ?? false,
      source: map['source'] as String? ?? 'rule_engine',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
