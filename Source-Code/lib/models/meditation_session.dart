class MeditationSession {
  const MeditationSession({
    required this.id,
    required this.completedAt,
    required this.durationMinutes,
    required this.mood,
  });

  final String id;
  final DateTime completedAt;
  final int durationMinutes;
  final String mood;

  Map<String, dynamic> toJson() => {
        'id': id,
        'completedAt': completedAt.toIso8601String(),
        'durationMinutes': durationMinutes,
        'mood': mood,
      };

  factory MeditationSession.fromJson(Map<String, dynamic> json) =>
      MeditationSession(
        id: json['id'] as String,
        completedAt: DateTime.parse(json['completedAt'] as String),
        durationMinutes: json['durationMinutes'] as int,
        mood: json['mood'] as String,
      );
}
