class UserFeedback {
  final String id;
  final String userId;
  final String activityId;
  final String historyId;
  final int helpfulRating; // 1 to 5
  final int moodAfter; // 1 to 5
  final String comment;
  final DateTime createdAt;

  const UserFeedback({
    required this.id,
    required this.userId,
    required this.activityId,
    required this.historyId,
    required this.helpfulRating,
    required this.moodAfter,
    this.comment = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'activityId': activityId,
        'historyId': historyId,
        'helpfulRating': helpfulRating,
        'moodAfter': moodAfter,
        'comment': comment,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserFeedback.fromMap(Map<String, dynamic> map) {
    return UserFeedback(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      activityId: map['activityId'] as String? ?? '',
      historyId: map['historyId'] as String? ?? '',
      helpfulRating: (map['helpfulRating'] as num?)?.toInt() ?? 4,
      moodAfter: (map['moodAfter'] as num?)?.toInt() ?? 4,
      comment: map['comment'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
