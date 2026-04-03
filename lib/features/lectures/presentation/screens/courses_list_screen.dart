import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_router.dart';
import '../../../../core/navigation/app_routes.dart';
import '../../../../shared/widgets/shell_frosted_app_bar.dart';
import '../../data/supabase_course_repository.dart';
import '../../domain/entities/course.dart';
import '../providers/course_providers.dart';
import '../widgets/premium_course_sheet.dart';
import 'main_shell_screen.dart';

class CoursesListScreen extends ConsumerStatefulWidget {
  const CoursesListScreen({super.key});

  @override
  ConsumerState<CoursesListScreen> createState() => _CoursesListScreenState();
}

class _CoursesListScreenState extends ConsumerState<CoursesListScreen> {
  Future<void> _onRefresh() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await ref.read(coursesListProvider.notifier).refresh();
  }

  Future<void> _addCourse() async {
    final v = await showPremiumCourseSheetWithValues(
      context,
      mode: CourseSheetMode.add,
    );
    if (!mounted) return;
    if (v == null) return;
    try {
      await ref.read(courseRepositoryProvider).createCourse(
            name: v.name,
            professor: v.professor.isEmpty ? null : v.professor,
            semester: v.semester.isEmpty ? null : v.semester,
          );
      if (!mounted) return;
      await _refreshCoursesAfterFrame();
      if (!mounted) return;
      await _showCourseAddedSweetAlert();
    } catch (e) {
      if (mounted) await _showCourseErrorSweetAlert('Could not create course: $e');
    }
  }

  Future<void> _showCourseAddedSweetAlert() async {
    if (!mounted) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, anim, _) {
        final scheme = Theme.of(ctx).colorScheme;
        final success = Color.lerp(Colors.teal, scheme.primary, 0.35)!;
        return Center(
          child: FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.88, end: 1).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Material(
                    color: scheme.surfaceContainerHigh.withValues(alpha: 0.96),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(26, 28, 26, 22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    success,
                                    scheme.tertiary,
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: success.withValues(alpha: 0.45),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 42,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'Success!',
                              style: Theme.of(ctx).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w900),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Course added successfully. Your list is up to date.',
                              textAlign: TextAlign.center,
                              style: Theme.of(ctx).textTheme.bodyLarge?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                    height: 1.35,
                                  ),
                            ),
                            const SizedBox(height: 26),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: const Text('Great'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showCourseErrorSweetAlert(String message) async {
    if (!mounted) return;
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, anim, _) {
        final scheme = Theme.of(ctx).colorScheme;
        return Center(
          child: FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Material(
                    color: scheme.surfaceContainerHigh.withValues(alpha: 0.96),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: scheme.error,
                              size: 48,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Something went wrong',
                              style: Theme.of(ctx).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w800),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              message,
                              textAlign: TextAlign.center,
                              style: Theme.of(ctx).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 22),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                child: const Text('OK'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _editCourse(Course c) async {
    final v = await showPremiumCourseSheetWithValues(
      context,
      mode: CourseSheetMode.edit,
      initialName: c.name,
      initialProfessor: c.professor ?? '',
      initialSemester: c.semester ?? '',
      readOnlyCode: c.code,
    );
    if (!mounted) return;
    if (v == null) return;
    try {
      await ref.read(courseRepositoryProvider).updateCourse(
            courseId: c.id,
            name: v.name,
            professor: v.professor.isEmpty ? null : v.professor,
            semester: v.semester.isEmpty ? null : v.semester,
          );
      if (!mounted) return;
      await _refreshCoursesAfterFrame();
      if (!mounted) return;
      _showSnackBar('Course updated');
    } catch (e) {
      _showSnackBar('Could not update: $e');
    }
  }

  void _showSnackBar(String message) {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmDelete(Course c) async {
    final ok = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (ctx, anim, _) {
        final scheme = Theme.of(ctx).colorScheme;
        return Center(
          child: FadeTransition(
            opacity: anim,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.92, end: 1).animate(
                CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Material(
                    color: scheme.surfaceContainerHigh.withValues(alpha: 0.94),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.warning_amber_rounded,
                                  color: scheme.error,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Delete course?',
                                    style: Theme.of(ctx)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Lectures stay in your library but will no longer be linked to this course.',
                              style: Theme.of(ctx).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.pop(ctx, false),
                                    child: const Text('Cancel'),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: scheme.error,
                                      foregroundColor: scheme.onError,
                                    ),
                                    onPressed: () => Navigator.pop(ctx, true),
                                    child: const Text('Delete'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
    if (ok == true && mounted) {
      await ref.read(courseRepositoryProvider).deleteCourse(c.id);
      if (mounted) await _refreshCoursesAfterFrame();
    }
  }

  Future<void> _refreshCoursesAfterFrame() async {
    await Future<void>.delayed(Duration.zero);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    await ref.read(coursesListProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final courses = ref.watch(coursesListProvider);
    final scheme = Theme.of(context).colorScheme;
    final pad = MainShellScreen.bodyPadding(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: shellFrostedAppBar(
        context,
        title: 'Courses',
        actions: [
          IconButton(
            tooltip: 'Add course',
            onPressed: _addCourse,
            icon: const Icon(Icons.add_rounded),
          ),
          IconButton(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: scheme.primary,
        displacement: 44,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            courses.when(
              data: (items) {
                final listBottom = pad.bottom + 24;
                if (items.isEmpty) {
                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(20, 12, 20, listBottom),
                    sliver: SliverToBoxAdapter(
                      child: _EmptyCoursesState(scheme: scheme),
                    ),
                  );
                }
                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, listBottom),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final c = items[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          key: ValueKey(c.id),
                          child: _PremiumCourseCard(
                            course: c,
                            onOpen: () => context.push(
                              '${AppRoutes.courses}/${c.id}',
                            ),
                            onEdit: () => _editCourse(c),
                            onDelete: () => _confirmDelete(c),
                          ),
                        );
                      },
                      childCount: items.length,
                    ),
                  ),
                );
              },
              loading: () => SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, pad.bottom + 24),
                sliver: const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
              ),
              error: (e, _) => SliverPadding(
                padding: EdgeInsets.fromLTRB(20, 12, 20, pad.bottom + 24),
                sliver: SliverToBoxAdapter(
                  child: Text('Failed loading courses: $e'),
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, 8 + pad.bottom),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Pull down to refresh your list.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCoursesState extends StatelessWidget {
  const _EmptyCoursesState({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        children: [
          Icon(Icons.school_outlined, size: 52, color: scheme.primary),
          const SizedBox(height: 14),
          Text(
            'No courses yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap + in the app bar to add a course. Your course code is assigned automatically.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class _PremiumCourseCard extends StatelessWidget {
  const _PremiumCourseCard({
    required this.course,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final Course course;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final letter = course.name.isNotEmpty
        ? course.name.characters.first.toUpperCase()
        : '?';

    return Material(
      borderRadius: BorderRadius.circular(22),
      elevation: 0,
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(22),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.42),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: scheme.shadow.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        scheme.primary.withValues(alpha: 0.9),
                        scheme.tertiary.withValues(alpha: 0.85),
                      ],
                    ),
                  ),
                  child: Text(
                    letter,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        course.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _MiniChip(
                            icon: Icons.tag_rounded,
                            label: course.code,
                            scheme: scheme,
                          ),
                          if (course.semester != null &&
                              course.semester!.isNotEmpty)
                            _MiniChip(
                              icon: Icons.calendar_today_rounded,
                              label: course.semester!,
                              scheme: scheme,
                            ),
                        ],
                      ),
                      if (course.professor != null &&
                          course.professor!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              size: 16,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                course.professor!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Edit',
                      icon: Icon(
                        Icons.edit_rounded,
                        color: scheme.primary,
                      ),
                      onPressed: () {
                        onEdit();
                      },
                    ),
                    IconButton(
                      tooltip: 'Delete',
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: scheme.error,
                      ),
                      onPressed: () {
                        onDelete();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({
    required this.icon,
    required this.label,
    required this.scheme,
  });

  final IconData icon;
  final String label;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onPrimaryContainer),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
          ),
        ],
      ),
    );
  }
}

/// Staggered entrance without [AnimationController] (avoids ticker/dispose
/// races with [RefreshIndicator] + provider rebuilds).