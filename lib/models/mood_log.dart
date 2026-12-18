class MoodLog {
  final String id;
  final String userId;
  final int moodScore; // 1 (Very low) to 5 (Calm & bright)
  final String moodLabel;
  final int energyLevel; // 1 to 5
  final double sleepHours;
  final String note;
  final DateTime createdAt;

  const MoodLog({
    required this.id,
    required this.userId,
    required this.moodScore,
    required this.moodLabel,
    this.energyLevel = 3,
    this.sleepHours = 6.0,
    this.note = '',
    required this.createdAt,
  });

  String get dayKey =>
      '${createdAt.year.toString().padLeft(4, '0')}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'moodScore': moodScore,
        'moodLabel': moodLabel,
        'energyLevel': energyLevel,
        'sleepHours': sleepHours,
        'note': note,
        'dayKey': dayKey,
        'createdAt': createdAt.toIso8601String(),
      };

  factory MoodLog.fromMap(Map<String, dynamic> map) {
    return MoodLog(
      id: map['id'] as String? ?? '',
      userId: map['userId'] as String? ?? '',
      moodScore: (map['moodScore'] as num?)?.toInt() ?? 3,
      moodLabel: map['moodLabel'] as String? ?? 'Steady',
      energyLevel: (map['energyLevel'] as num?)?.toInt() ?? 3,
      sleepHours: (map['sleepHours'] as num?)?.toDouble() ?? 6.0,
      note: map['note'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
