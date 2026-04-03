enum LectureStatus { draft, processing, completed, failed }

class Lecture {
  const Lecture({
    required this.id,
    required this.userId,
    required this.title,
    this.audioUrl,
    this.courseId,
    required this.status,
    required this.createdAt,
    this.transcript,
    this.summary,
    this.wordUrl,
    this.duration,
    this.bulletPoints = const [],
    this.keyConcepts = const [],
  });

  final String id;
  final String userId;
  final String title;
  final String? audioUrl;
  final String? courseId;
  final String? transcript;
  final String? summary;
  final String? wordUrl;
  final int? duration;
  final LectureStatus status;
  final DateTime createdAt;
  final List<String> bulletPoints;
  final List<String> keyConcepts;

  factory Lecture.fromMap(Map<String, dynamic> map) {
    final status = switch (map['status']) {
      'draft' => LectureStatus.draft,
      'completed' => LectureStatus.completed,
      'failed' => LectureStatus.failed,
      _ => LectureStatus.processing,
    };
    return Lecture(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      audioUrl: map['audio_url'] as String?,
      courseId: map['course_id'] as String?,
      transcript: map['transcript'] as String?,
      summary: map['summary'] as String?,
      wordUrl: map['word_url'] as String?,
      duration: map['duration'] as int?,
      status: status,
      createdAt: DateTime.parse(map['created_at'] as String),
      bulletPoints: List<String>.from(
        map['bullet_points'] as List? ?? const [],
      ),
      keyConcepts: List<String>.from(map['key_concepts'] as List? ?? const []),
    );
  }

  bool get isDraft => status == LectureStatus.draft;
}
