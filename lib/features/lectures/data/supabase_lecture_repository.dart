import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_env.dart';
import '../../../core/services/supabase_service.dart';
import '../domain/entities/lecture.dart';
import '../domain/repositories/lecture_repository.dart';

final lectureRepositoryProvider = Provider<LectureRepository>((ref) {
  return SupabaseLectureRepository(ref.watch(supabaseClientProvider));
});

class SupabaseLectureRepository implements LectureRepository {
  SupabaseLectureRepository(this._client);

  final SupabaseClient _client;
  static const _bucket = 'lectures';

  @override
  Stream<List<Lecture>> watchLectures() {
    final uid = _client.auth.currentUser!.id;
    return _client
        .from('lectures')
        .stream(primaryKey: ['id'])
        .eq('user_id', uid)
        .order('created_at')
        .map((rows) => rows.map(Lecture.fromMap).toList().reversed.toList());
  }

  @override
  Stream<List<Lecture>> watchLecturesForCourse(String courseId) {
    final uid = _client.auth.currentUser!.id;
    return _client
        .from('lectures')
        .stream(primaryKey: ['id'])
        .eq('user_id', uid)
        .order('created_at')
        .map(
          (rows) => rows
              .where((r) => r['course_id'] == courseId)
              .map(Lecture.fromMap)
              .toList()
              .reversed
              .toList(),
        );
  }

  @override
  Future<Lecture> createLecture({
    required String lectureId,
    required String title,
    required String audioStoragePath,
    required int durationSeconds,
    String? courseId,
  }) async {
    final uid = _client.auth.currentUser!.id;
    final inserted = await _client
        .from('lectures')
        .insert({
          'user_id': uid,
          'id': lectureId,
          'title': title,
          'audio_url': audioStoragePath,
          'duration': durationSeconds,
          'status': 'processing',
          'course_id': courseId,
        })
        .select()
        .single();
    return Lecture.fromMap(inserted);
  }

  @override
  Future<Lecture> createDraftLecture({
    required String lectureId,
    required String title,
    required String courseId,
  }) async {
    final uid = _client.auth.currentUser!.id;
    final inserted = await _client
        .from('lectures')
        .insert({
          'user_id': uid,
          'id': lectureId,
          'title': title,
          'course_id': courseId,
          'status': 'draft',
        })
        .select()
        .single();
    return Lecture.fromMap(inserted);
  }

  @override
  Future<Lecture> updateLectureAfterRecording({
    required String lectureId,
    required String audioStoragePath,
    required int durationSeconds,
  }) async {
    final updated = await _client
        .from('lectures')
        .update({
          'audio_url': audioStoragePath,
          'duration': durationSeconds,
          'status': 'processing',
          'error_message': null,
        })
        .eq('id', lectureId)
        .select()
        .single();
    return Lecture.fromMap(updated);
  }

  @override
  Future<void> uploadAudio({
    required String lectureId,
    required String filePath,
    required String storagePath,
  }) async {
    await _client.storage
        .from(_bucket)
        .upload(
          storagePath,
          File(filePath),
          fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: true,
            contentType: 'audio/mpeg',
          ),
        );
  }

  @override
  Future<void> triggerProcessing(String lectureId) async {
    await _client.functions.invoke(
      AppEnv.edgeFunctionName,
      body: {'lectureId': lectureId},
    );
  }

  @override
  Future<Lecture> getLectureById(String lectureId) async {
    final row = await _client
        .from('lectures')
        .select()
        .eq('id', lectureId)
        .single();
    return Lecture.fromMap(row);
  }

  @override
  Future<void> deleteLecture(String lectureId) async {
    final uid = _client.auth.currentUser!.id;
    try {
      await _client.storage.from(_bucket).remove([
        '$uid/$lectureId.mp3',
        '$uid/$lectureId.docx',
      ]);
    } catch (_) {
      // Objects may be missing (draft, failed upload, etc.)
    }
    await _client
        .from('lectures')
        .delete()
        .eq('id', lectureId)
        .eq('user_id', uid);
  }

  @override
  Future<void> clearHistory() async {
    final uid = _client.auth.currentUser!.id;
    await _client.from('lectures').delete().eq('user_id', uid);
  }
}
