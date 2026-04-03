import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/services/supabase_service.dart';
import '../../data/supabase_lecture_repository.dart';
import '../../domain/entities/lecture.dart';

final lecturesStreamProvider = StreamProvider<List<Lecture>>((ref) {
  return ref.watch(lectureRepositoryProvider).watchLectures();
});

final lecturesForCourseStreamProvider =
    StreamProvider.family<List<Lecture>, String>((ref, courseId) {
  return ref.watch(lectureRepositoryProvider).watchLecturesForCourse(courseId);
});

/// After deletes (or other mutations realtime may not reflect immediately),
/// invalidating these providers resubscribes streams so lists stay in sync.
void refreshLectureListProviders(WidgetRef ref, {String? courseId}) {
  ref.invalidate(lecturesStreamProvider);
  final cid = courseId;
  if (cid != null && cid.isNotEmpty) {
    ref.invalidate(lecturesForCourseStreamProvider(cid));
  }
}

class LectureUploadState {
  const LectureUploadState({
    this.isUploading = false,
    this.progress = 0,
    this.errorMessage,
  });

  final bool isUploading;
  final double progress;
  final String? errorMessage;

  LectureUploadState copyWith({
    bool? isUploading,
    double? progress,
    String? errorMessage,
  }) {
    return LectureUploadState(
      isUploading: isUploading ?? this.isUploading,
      progress: progress ?? this.progress,
      errorMessage: errorMessage,
    );
  }
}

class LectureUploadController extends Notifier<LectureUploadState> {
  final _uuid = const Uuid();

  @override
  LectureUploadState build() => const LectureUploadState();

  Future<String> createAndUpload({
    required String localFilePath,
    required int durationSeconds,
    String? courseId,
    String? existingLectureId,
  }) async {
    state = const LectureUploadState(isUploading: true, progress: 0.1);
    try {
      final client = ref.read(supabaseClientProvider);
      final userId = client.auth.currentUser!.id;
      final lectureId = existingLectureId ?? _uuid.v4();
      final storagePath = '$userId/$lectureId.mp3';
      final repo = ref.read(lectureRepositoryProvider);

      if (existingLectureId != null) {
        await repo.updateLectureAfterRecording(
          lectureId: lectureId,
          audioStoragePath: 'lectures/$storagePath',
          durationSeconds: durationSeconds,
        );
      } else {
        await repo.createLecture(
          lectureId: lectureId,
          title: 'Lecture ${DateTime.now()}',
          audioStoragePath: 'lectures/$storagePath',
          durationSeconds: durationSeconds,
          courseId: courseId,
        );
      }
      state = state.copyWith(progress: 0.4);

      await repo.uploadAudio(
        lectureId: lectureId,
        filePath: localFilePath,
        storagePath: storagePath,
      );
      state = state.copyWith(progress: 0.8);

      await repo.triggerProcessing(lectureId);
      state = const LectureUploadState(isUploading: false, progress: 1);
      ref.invalidate(lectureDetailProvider(lectureId));
      ref.invalidate(lecturesStreamProvider);
      final cid = courseId;
      if (cid != null && cid.isNotEmpty) {
        ref.invalidate(lecturesForCourseStreamProvider(cid));
      }
      return lectureId;
    } catch (e) {
      state = LectureUploadState(
        isUploading: false,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> clearHistory() =>
      ref.read(lectureRepositoryProvider).clearHistory();
}

final lectureUploadControllerProvider =
    NotifierProvider<LectureUploadController, LectureUploadState>(
      LectureUploadController.new,
    );

final lectureDetailProvider =
    FutureProvider.autoDispose.family<Lecture, String>((ref, id) {
  return ref.watch(lectureRepositoryProvider).getLectureById(id);
});
