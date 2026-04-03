import '../entities/lecture.dart';

abstract class LectureRepository {
  Stream<List<Lecture>> watchLectures();

  Stream<List<Lecture>> watchLecturesForCourse(String courseId);

  Future<Lecture> createLecture({
    required String lectureId,
    required String title,
    required String audioStoragePath,
    required int durationSeconds,
    String? courseId,
  });

  Future<Lecture> createDraftLecture({
    required String lectureId,
    required String title,
    required String courseId,
  });

  Future<Lecture> updateLectureAfterRecording({
    required String lectureId,
    required String audioStoragePath,
    required int durationSeconds,
  });

  Future<void> uploadAudio({
    required String lectureId,
    required String filePath,
    required String storagePath,
  });

  Future<void> triggerProcessing(String lectureId);

  Future<Lecture> getLectureById(String lectureId);

  /// Removes the row and best-effort deletes `userId/lectureId.mp3` and `.docx` in storage.
  Future<void> deleteLecture(String lectureId);

  Future<void> clearHistory();
}
