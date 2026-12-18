enum ActivityCategory {
  breathing('breathing', 'Breathing'),
  meditation('meditation', 'Meditation'),
  yoga('yoga', 'Gentle Yoga'),
  walking('walking', 'Walking'),
  relaxation('relaxation', 'Relaxation'),
  music('music', 'Calming Music'),
  journaling('journaling', 'Journaling'),
  social('social', 'Social Support'),
  rest('rest', 'Rest & Sleep'),
  professional('professional', 'Professional Support');

  final String id;
  final String label;

  const ActivityCategory(this.id, this.label);

  static ActivityCategory fromId(String? id) {
    return ActivityCategory.values.firstWhere(
      (e) => e.id == id,
      orElse: () => ActivityCategory.breathing,
    );
  }
}

class WellnessActivity {
  final String id;
  final ActivityCategory category;
  final String title;
  final String description;
  final int durationMinutes;
  final bool requiresMedicalClearance;
  final List<String> instructions;

  const WellnessActivity({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.durationMinutes,
    this.requiresMedicalClearance = false,
    required this.instructions,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category.id,
        'title': title,
        'description': description,
        'durationMinutes': durationMinutes,
        'requiresMedicalClearance': requiresMedicalClearance,
        'instructions': instructions,
      };

  factory WellnessActivity.fromMap(Map<String, dynamic> map) {
    return WellnessActivity(
      id: map['id'] as String? ?? '',
      category: ActivityCategory.fromId(map['category'] as String?),
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 5,
      requiresMedicalClearance:
          map['requiresMedicalClearance'] as bool? ?? false,
      instructions: List<String>.from(map['instructions'] ?? const []),
    );
  }
}

class ActivityHistory {
  final String id;
  final String userId;
  final String activityId;
  final String activityTitle;
  final ActivityCategory category;
  final int durationSeconds;
  final bool completed;
  final DateTime startedAt;
  final DateTime completedAt;

  const ActivityHistory({
    required this.id,
    required this.userId,
    required this.activityId,
    required this.activityTitle,
    required this.category,
    required this.durationSeconds,
    required this.completed,
    required this.startedAt,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'activityId': activityId,
        'activityTitle': activityTitle,
        'category': category.id,
        'durationSeconds': durationSeconds,
        'completed': completed,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt.toIso8601String(),
      };

  factory ActivityHistory.fromMap(Map<String, dynamic> map) {
    return ActivityHistory(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      activityId: map['activityId'] as String? ?? '',
      activityTitle: map['activityTitle'] as String? ?? '',
      category: ActivityCategory.fromId(map['category'] as String?),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      completed: map['completed'] as bool? ?? true,
      startedAt:
          DateTime.tryParse(map['startedAt'] as String? ?? '') ?? DateTime.now(),
      completedAt: DateTime.tryParse(map['completedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
