class Course {
  const Course({
    required this.id,
    required this.userId,
    required this.code,
    required this.name,
    this.professor,
    this.semester,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String code;
  final String name;
  final String? professor;
  final String? semester;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory Course.fromMap(Map<String, dynamic> map) {
    String s(dynamic v) => v == null ? '' : v.toString();

    return Course(
      id: s(map['id']),
      userId: s(map['user_id']),
      code: s(map['code']),
      name: s(map['name']),
      professor: map['professor'] as String?,
      semester: map['semester'] as String?,
      createdAt: DateTime.parse(s(map['created_at'])),
      updatedAt: DateTime.parse(s(map['updated_at'])),
    );
  }
}
