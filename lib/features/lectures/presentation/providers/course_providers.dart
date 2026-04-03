import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/data/auth_repository.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/supabase_course_repository.dart';
import '../../domain/entities/course.dart';

/// REST-backed list (no [StreamController]) so pull-to-refresh and rebuilds
/// do not race Riverpod / [InheritedWidget] teardown (`_dependents.isEmpty`).
final coursesListProvider =
    AsyncNotifierProvider<CoursesListNotifier, List<Course>>(
  CoursesListNotifier.new,
);

class CoursesListNotifier extends AsyncNotifier<List<Course>> {
  @override
  Future<List<Course>> build() async {
    // Re-run when auth changes so we don't stay on [] from a pre-session frame.
    ref.watch(authStateProvider);
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) {
      return [];
    }
    return ref.read(courseRepositoryProvider).fetchCourses();
  }

  /// Fetches without an intermediate [AsyncLoading] so the courses UI does not
  /// swap the whole sliver tree (avoids `_dependents.isEmpty` during FAB/shell).
  Future<void> refresh() async {
    try {
      final next = await ref.read(courseRepositoryProvider).fetchCourses();
      state = AsyncData(next);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}
