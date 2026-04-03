class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  /// Main shell tab: dashboard with course slider and stats.
  static const home = '/home';
  static const courses = '/courses';
  static const library = '/library';
  static const recordLecture = '/record';
  static const lectureDetails = '/lecture';
  static const settings = '/settings';
  static const settingsAppearance = '/settings/appearance';
  static const settingsData = '/settings/data';
  static const settingsAccount = '/settings/account';
  static const settingsAbout = '/settings/about';
}

/// Optional args when opening [AppRoutes.recordLecture].
class RecordLectureArgs {
  const RecordLectureArgs({this.courseId, this.lectureId});

  final String? courseId;
  final String? lectureId;
}
