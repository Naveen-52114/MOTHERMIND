class NotificationRecord {
  final String id;
  final String userId;
  final String type;
  final String title;
  final DateTime scheduledTime;
  final bool enabled;

  const NotificationRecord({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.scheduledTime,
    required this.enabled,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'type': type,
        'title': title,
        'scheduledTime': scheduledTime.toIso8601String(),
        'enabled': enabled,
      };

  factory NotificationRecord.fromMap(Map<String, dynamic> map) {
    return NotificationRecord(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      type: map['type'] as String? ?? 'daily_assessment',
      title: map['title'] as String? ?? 'Gentle check-in reminder',
      scheduledTime: DateTime.tryParse(map['scheduledTime'] as String? ?? '') ??
          DateTime.now(),
      enabled: map['enabled'] as bool? ?? true,
    );
  }
}

class UserPreferences {
  final String userId;
  final bool notificationsEnabled;
  final int dailyAssessmentHour;
  final int dailyAssessmentMinute;
  final bool moodCheckinEnabled;
  final int moodCheckinHour;
  final int moodCheckinMinute;
  final bool breathingReminderEnabled;
  final int breathingHour;
  final int breathingMinute;
  final bool meditationReminderEnabled;
  final int meditationHour;
  final int meditationMinute;
  final String activityReminderFrequency; // 'daily' | 'twice_daily' | 'every_two_days' | 'off'
  final int activityReminderHour;
  final int activityReminderMinute;
  final int reassessmentIntervalDays; // 7 or 14
  final bool aiCompanionEnabled;
  final DateTime updatedAt;

  const UserPreferences({
    required this.userId,
    this.notificationsEnabled = true,
    this.dailyAssessmentHour = 10,
    this.dailyAssessmentMinute = 0,
    this.moodCheckinEnabled = true,
    this.moodCheckinHour = 19,
    this.moodCheckinMinute = 30,
    this.breathingReminderEnabled = true,
    this.breathingHour = 14,
    this.breathingMinute = 30,
    this.meditationReminderEnabled = false,
    this.meditationHour = 21,
    this.meditationMinute = 0,
    this.activityReminderFrequency = 'daily',
    this.activityReminderHour = 16,
    this.activityReminderMinute = 0,
    this.reassessmentIntervalDays = 7,
    this.aiCompanionEnabled = false,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'notificationsEnabled': notificationsEnabled,
        'dailyAssessmentHour': dailyAssessmentHour,
        'dailyAssessmentMinute': dailyAssessmentMinute,
        'moodCheckinEnabled': moodCheckinEnabled,
        'moodCheckinHour': moodCheckinHour,
        'moodCheckinMinute': moodCheckinMinute,
        'breathingReminderEnabled': breathingReminderEnabled,
        'breathingHour': breathingHour,
        'breathingMinute': breathingMinute,
        'meditationReminderEnabled': meditationReminderEnabled,
        'meditationHour': meditationHour,
        'meditationMinute': meditationMinute,
        'activityReminderFrequency': activityReminderFrequency,
        'activityReminderHour': activityReminderHour,
        'activityReminderMinute': activityReminderMinute,
        'reassessmentIntervalDays': reassessmentIntervalDays,
        'aiCompanionEnabled': aiCompanionEnabled,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      userId: map['userId'] as String? ?? '',
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
      dailyAssessmentHour:
          (map['dailyAssessmentHour'] as num?)?.toInt() ?? 10,
      dailyAssessmentMinute:
          (map['dailyAssessmentMinute'] as num?)?.toInt() ?? 0,
      moodCheckinEnabled: map['moodCheckinEnabled'] as bool? ?? true,
      moodCheckinHour: (map['moodCheckinHour'] as num?)?.toInt() ?? 19,
      moodCheckinMinute: (map['moodCheckinMinute'] as num?)?.toInt() ?? 30,
      breathingReminderEnabled:
          map['breathingReminderEnabled'] as bool? ?? true,
      breathingHour: (map['breathingHour'] as num?)?.toInt() ?? 14,
      breathingMinute: (map['breathingMinute'] as num?)?.toInt() ?? 30,
      meditationReminderEnabled:
          map['meditationReminderEnabled'] as bool? ?? false,
      meditationHour: (map['meditationHour'] as num?)?.toInt() ?? 21,
      meditationMinute: (map['meditationMinute'] as num?)?.toInt() ?? 0,
      activityReminderFrequency:
          map['activityReminderFrequency'] as String? ?? 'daily',
      activityReminderHour:
          (map['activityReminderHour'] as num?)?.toInt() ?? 16,
      activityReminderMinute:
          (map['activityReminderMinute'] as num?)?.toInt() ?? 0,
      reassessmentIntervalDays:
          (map['reassessmentIntervalDays'] as num?)?.toInt() ?? 7,
      aiCompanionEnabled: map['aiCompanionEnabled'] as bool? ?? false,
      updatedAt:
          DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  UserPreferences copyWith({
    bool? notificationsEnabled,
    int? dailyAssessmentHour,
    int? dailyAssessmentMinute,
    bool? moodCheckinEnabled,
    int? moodCheckinHour,
    int? moodCheckinMinute,
    bool? breathingReminderEnabled,
    int? breathingHour,
    int? breathingMinute,
    bool? meditationReminderEnabled,
    int? meditationHour,
    int? meditationMinute,
    String? activityReminderFrequency,
    int? activityReminderHour,
    int? activityReminderMinute,
    int? reassessmentIntervalDays,
    bool? aiCompanionEnabled,
  }) {
    return UserPreferences(
      userId: userId,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      dailyAssessmentHour: dailyAssessmentHour ?? this.dailyAssessmentHour,
      dailyAssessmentMinute:
          dailyAssessmentMinute ?? this.dailyAssessmentMinute,
      moodCheckinEnabled: moodCheckinEnabled ?? this.moodCheckinEnabled,
      moodCheckinHour: moodCheckinHour ?? this.moodCheckinHour,
      moodCheckinMinute: moodCheckinMinute ?? this.moodCheckinMinute,
      breathingReminderEnabled:
          breathingReminderEnabled ?? this.breathingReminderEnabled,
      breathingHour: breathingHour ?? this.breathingHour,
      breathingMinute: breathingMinute ?? this.breathingMinute,
      meditationReminderEnabled:
          meditationReminderEnabled ?? this.meditationReminderEnabled,
      meditationHour: meditationHour ?? this.meditationHour,
      meditationMinute: meditationMinute ?? this.meditationMinute,
      activityReminderFrequency:
          activityReminderFrequency ?? this.activityReminderFrequency,
      activityReminderHour: activityReminderHour ?? this.activityReminderHour,
      activityReminderMinute:
          activityReminderMinute ?? this.activityReminderMinute,
      reassessmentIntervalDays:
          reassessmentIntervalDays ?? this.reassessmentIntervalDays,
      aiCompanionEnabled: aiCompanionEnabled ?? this.aiCompanionEnabled,
      updatedAt: DateTime.now(),
    );
  }
}
