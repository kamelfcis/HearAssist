import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../domain/entities/course.dart';
import '../domain/repositories/course_repository.dart';

final courseRepositoryProvider = Provider<CourseRepository>((ref) {
  return SupabaseCourseRepository(ref.read(supabaseClientProvider));
});

class SupabaseCourseRepository implements CourseRepository {
  SupabaseCourseRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Course>> fetchCourses() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return [];

    // Match lectures query style (ascending order + reverse in Dart).
    final data = await _client
        .from('courses')
        .select(
          'id, user_id, code, name, professor, semester, created_at, updated_at',
        )
        .eq('user_id', uid)
        .order('created_at');
    final rows = data as List<dynamic>? ?? [];
    return rows
        .map((e) => Course.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList()
        .reversed
        .toList();
  }

  int _maxNumericCodeFromRows(List<Map<String, dynamic>> rows) {
    var maxN = 0;
    for (final row in rows) {
      final code = (row['code'] as String?)?.trim() ?? '';
      if (code.isEmpty) continue;
      final direct = int.tryParse(code);
      if (direct != null) {
        if (direct > maxN) maxN = direct;
        continue;
      }
      final match = RegExp(r'(\d+)').allMatches(code).map((m) => m.group(1)!);
      for (final g in match) {
        final n = int.tryParse(g);
        if (n != null && n > maxN) maxN = n;
      }
    }
    return maxN;
  }

  Future<String> _nextCourseCode() async {
    final uid = _client.auth.currentUser!.id;
    final rows = await _client.from('courses').select('code').eq('user_id', uid);
    final list = (rows as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final next = _maxNumericCodeFromRows(list) + 1;
    return next.toString().padLeft(4, '0');
  }

  bool _isUniqueViolation(Object e) {
    final s = e.toString().toLowerCase();
    return s.contains('duplicate') ||
        s.contains('unique') ||
        s.contains('23505');
  }

  @override
  Future<Course> createCourse({
    required String name,
    String? professor,
    String? semester,
  }) async {
    final uid = _client.auth.currentUser!.id;
    Object? lastError;
    for (var attempt = 0; attempt < 6; attempt++) {
      final code = await _nextCourseCode();
      try {
        final inserted = await _client
            .from('courses')
            .insert({
              'user_id': uid,
              'code': code,
              'name': name,
              'professor': professor,
              'semester': semester,
            })
            .select()
            .single();
        return Course.fromMap(inserted);
      } catch (e) {
        lastError = e;
        if (_isUniqueViolation(e)) {
          continue;
        }
        rethrow;
      }
    }
    throw Exception('Could not allocate a unique course code: $lastError');
  }

  @override
  Future<Course> updateCourse({
    required String courseId,
    required String name,
    String? professor,
    String? semester,
  }) async {
    final updated = await _client
        .from('courses')
        .update({
          'name': name,
          'professor': professor,
          'semester': semester,
        })
        .eq('id', courseId)
        .select()
        .single();
    return Course.fromMap(updated);
  }

  @override
  Future<void> deleteCourse(String courseId) async {
    await _client.from('courses').delete().eq('id', courseId);
  }
}
