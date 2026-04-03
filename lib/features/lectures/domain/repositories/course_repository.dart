import '../entities/course.dart';

abstract class CourseRepository {
  Future<List<Course>> fetchCourses();

  /// [code] is allocated automatically per student (numeric string, zero-padded).
  Future<Course> createCourse({
    required String name,
    String? professor,
    String? semester,
  });

  Future<Course> updateCourse({
    required String courseId,
    required String name,
    String? professor,
    String? semester,
  });

  Future<void> deleteCourse(String courseId);
}
