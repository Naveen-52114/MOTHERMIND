enum PhysicalRecoveryStatus {
  restingOnly('resting_only', 'Immediate Postpartum Rest (No Exercise)', false),
  lightMobility('light_mobility', 'Light Indoor Mobility Only', false),
  clearedGentleExercise('cleared_gentle_exercise', 'Clinician Cleared for Gentle Exercise', true),
  fullClearance('full_clearance', 'Full Postpartum Clearance', true);

  final String id;
  final String label;
  final bool allowsPhysicalActivities;

  const PhysicalRecoveryStatus(this.id, this.label, this.allowsPhysicalActivities);

  static PhysicalRecoveryStatus fromId(String? id) {
    return PhysicalRecoveryStatus.values.firstWhere(
      (e) => e.id == id,
      orElse: () => PhysicalRecoveryStatus.restingOnly,
    );
  }
}

enum FamilySupportLevel {
  strong('strong', 'Strong daily support'),
  moderate('moderate', 'Moderate support'),
  limited('limited', 'Limited support'),
  none('none', 'Mostly on my own');

  final String id;
  final String label;

  const FamilySupportLevel(this.id, this.label);

  static FamilySupportLevel fromId(String? id) {
    return FamilySupportLevel.values.firstWhere(
      (e) => e.id == id,
      orElse: () => FamilySupportLevel.moderate,
    );
  }
}

class UserProfile {
  final String uid;
  final String fullName;
  final int age;
  final DateTime deliveryDate;
  final String? deliveryType;
  final String preferredLanguage;
  final PhysicalRecoveryStatus physicalRecoveryStatus;
  final String emotionalBaseline;
  final FamilySupportLevel familySupportLevel;
  final String trustedContactName;
  final String trustedContactPhone;
  final bool consentAccepted;
  final DateTime? consentTimestamp;
  final bool aiPersonalizationConsent;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserProfile({
    required this.uid,
    required this.fullName,
    required this.age,
    required this.deliveryDate,
    this.deliveryType,
    required this.preferredLanguage,
    required this.physicalRecoveryStatus,
    required this.emotionalBaseline,
    required this.familySupportLevel,
    this.trustedContactName = '',
    this.trustedContactPhone = '',
    required this.consentAccepted,
    this.consentTimestamp,
    this.aiPersonalizationConsent = false,
    required this.createdAt,
    required this.updatedAt,
  });

  int get postpartumDays =>
      DateTime.now().difference(deliveryDate).inDays.clamp(0, 1000);

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'fullName': fullName,
        'age': age,
        'deliveryDate': deliveryDate.toIso8601String(),
        'deliveryType': deliveryType,
        'preferredLanguage': preferredLanguage,
        'physicalRecoveryStatus': physicalRecoveryStatus.id,
        'emotionalBaseline': emotionalBaseline,
        'familySupportLevel': familySupportLevel.id,
        'trustedContactName': trustedContactName,
        'trustedContactPhone': trustedContactPhone,
        'consentAccepted': consentAccepted,
        'consentTimestamp': consentTimestamp?.toIso8601String(),
        'aiPersonalizationConsent': aiPersonalizationConsent,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      age: (map['age'] as num?)?.toInt() ?? 28,
      deliveryDate: DateTime.tryParse(map['deliveryDate'] as String? ?? '') ??
          DateTime.now(),
      deliveryType: map['deliveryType'] as String?,
      preferredLanguage: map['preferredLanguage'] as String? ?? 'English',
      physicalRecoveryStatus: PhysicalRecoveryStatus.fromId(
        map['physicalRecoveryStatus'] as String?,
      ),
      emotionalBaseline: map['emotionalBaseline'] as String? ?? 'Steady',
      familySupportLevel: FamilySupportLevel.fromId(
        map['familySupportLevel'] as String?,
      ),
      trustedContactName: map['trustedContactName'] as String? ?? '',
      trustedContactPhone: map['trustedContactPhone'] as String? ?? '',
      consentAccepted: map['consentAccepted'] as bool? ?? false,
      consentTimestamp:
          DateTime.tryParse(map['consentTimestamp'] as String? ?? ''),
      aiPersonalizationConsent:
          map['aiPersonalizationConsent'] as bool? ?? false,
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  UserProfile copyWith({
    String? fullName,
    int? age,
    DateTime? deliveryDate,
    String? deliveryType,
    String? preferredLanguage,
    PhysicalRecoveryStatus? physicalRecoveryStatus,
    String? emotionalBaseline,
    FamilySupportLevel? familySupportLevel,
    String? trustedContactName,
    String? trustedContactPhone,
    bool? consentAccepted,
    DateTime? consentTimestamp,
    bool? aiPersonalizationConsent,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      deliveryDate: deliveryDate ?? this.deliveryDate,
      deliveryType: deliveryType ?? this.deliveryType,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      physicalRecoveryStatus:
          physicalRecoveryStatus ?? this.physicalRecoveryStatus,
      emotionalBaseline: emotionalBaseline ?? this.emotionalBaseline,
      familySupportLevel: familySupportLevel ?? this.familySupportLevel,
      trustedContactName: trustedContactName ?? this.trustedContactName,
      trustedContactPhone: trustedContactPhone ?? this.trustedContactPhone,
      consentAccepted: consentAccepted ?? this.consentAccepted,
      consentTimestamp: consentTimestamp ?? this.consentTimestamp,
      aiPersonalizationConsent:
          aiPersonalizationConsent ?? this.aiPersonalizationConsent,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }
}
