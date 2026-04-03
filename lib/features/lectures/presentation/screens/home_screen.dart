import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/services/unsplash_carousel_service.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/home_spotlight_carousel.dart';
import '../../../../shared/widgets/shell_frosted_app_bar.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../domain/entities/course.dart';
import '../../domain/entities/lecture.dart';
import '../providers/course_providers.dart';
import '../providers/lecture_controller.dart';
import '../providers/unsplash_carousel_provider.dart';
import 'main_shell_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final courses = ref.watch(coursesListProvider);
    final lectures = ref.watch(lecturesStreamProvider);
    final spotlight = ref.watch(unsplashCarouselSlidesProvider);
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final pad = MainShellScreen.bodyPadding(context);
    final firstName = user?.email?.split('@').first ?? 'Student';
    final topContent =
        MediaQuery.paddingOf(context).top + kToolbarHeight + 12;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: shellFrostedAppBar(
        context,
        title: '',
        titleWidget: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded, color: scheme.primary, size: 24),
            const SizedBox(width: 10),
            Text(
              'Home',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(22, topContent, 22, pad.bottom),
        children: [
          ShaderMask(
            blendMode: BlendMode.srcIn,
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                scheme.primary,
                scheme.tertiary,
                Color.lerp(scheme.primary, scheme.secondary, 0.5)!,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: Text(
              'Wonder,\ncaptured.',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                height: 1.12,
                letterSpacing: -0.5,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Hi, $firstName',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Your courses, lectures, and momentum — distilled into one calm dashboard.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(
            icon: Icons.explore_rounded,
            label: 'Spotlight',
            scheme: scheme,
          ),
          const SizedBox(height: 4),
          Text(
            'Curated visuals — learning, care, and technology.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          spotlight.when(
            data: (slides) => HomeSpotlightCarousel(slides: slides),
            loading: () => const SizedBox(
              height: 222,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => HomeSpotlightCarousel(
              slides: UnsplashCarouselService.fallbackSlides,
            ),
          ),
          const SizedBox(height: 28),
          _SectionTitle(
            icon: Icons.menu_book_rounded,
            label: 'Your courses',
            scheme: scheme,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 184,
            child: courses.when(
              data: (items) => _CourseSlider(courses: items),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Text(
                  'Could not load courses',
                  style: TextStyle(color: scheme.error),
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),
          _SectionTitle(
            icon: Icons.insights_rounded,
            label: 'Pulse',
            scheme: scheme,
          ),
          const SizedBox(height: 4),
          Text(
            'Live stats from your library',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          _StatisticsSection(lecturesAsync: lectures, coursesAsync: courses),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.icon,
    required this.label,
    required this.scheme,
  });

  final IconData icon;
  final String label;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              colors: [
                scheme.primary.withValues(alpha: 0.22),
                scheme.tertiary.withValues(alpha: 0.18),
              ],
            ),
            border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
          child: Icon(icon, size: 20, color: scheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 4),
              Container(
                height: 3,
                width: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.tertiary],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CourseSlider extends StatelessWidget {
  const _CourseSlider({required this.courses});

  final List<Course> courses;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (courses.isEmpty) {
      return ListView(
        scrollDirection: Axis.horizontal,
        children: [
          SizedBox(
            width: 292,
            child: GlassCard(
              padding: const EdgeInsets.all(22),
              child: InkWell(
                onTap: () => context.go(AppRoutes.courses),
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_circle_outline_rounded,
                      size: 44,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Begin your journey',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add a course — your code is created for you. One tap to open the catalog.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: courses.length,
      separatorBuilder: (context, index) => const SizedBox(width: 14),
      itemBuilder: (context, i) {
        final c = courses[i];
        return _HomeCourseCard(
          course: c,
          onTap: () => context.push('${AppRoutes.courses}/${c.id}'),
        );
      },
    );
  }
}

class _HomeCourseCard extends StatelessWidget {
  const _HomeCourseCard({
    required this.course,
    required this.onTap,
  });

  final Course course;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final letter = course.name.isNotEmpty
        ? course.name.characters.first.toUpperCase()
        : '?';

    return SizedBox(
      width: 278,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  scheme.surfaceContainerHigh.withValues(alpha: 0.35),
                ],
              ),
              border: Border.all(
                width: 1.2,
                color: Color.lerp(scheme.primary, scheme.outlineVariant, 0.65)!
                    .withValues(alpha: 0.45),
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.07),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              scheme.primary.withValues(alpha: 0.95),
                              scheme.tertiary.withValues(alpha: 0.88),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.35),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          letter,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: scheme.onPrimary,
                                    fontWeight: FontWeight.w900,
                                  ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          course.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _HomeChip(
                        icon: Icons.tag_rounded,
                        label: course.code,
                        scheme: scheme,
                      ),
                      if (course.semester != null &&
                          course.semester!.isNotEmpty)
                        _HomeChip(
                          icon: Icons.calendar_today_rounded,
                          label: course.semester!,
                          scheme: scheme,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeChip extends StatelessWidget {
  const _HomeChip({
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
        color: scheme.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: scheme.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: scheme.onPrimaryContainer),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onPrimaryContainer,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatisticsSection extends StatelessWidget {
  const _StatisticsSection({
    required this.lecturesAsync,
    required this.coursesAsync,
  });

  final AsyncValue<List<Lecture>> lecturesAsync;
  final AsyncValue<List<Course>> coursesAsync;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final courseCount = coursesAsync.when(
      data: (c) => c.length,
      loading: () => null,
      error: (_, _) => null,
    );

    final stats = lecturesAsync.when(
      data: (lectures) {
        var completed = 0;
        var processing = 0;
        var failed = 0;
        var draft = 0;
        for (final l in lectures) {
          switch (l.status) {
            case LectureStatus.completed:
              completed++;
            case LectureStatus.processing:
              processing++;
            case LectureStatus.failed:
              failed++;
            case LectureStatus.draft:
              draft++;
          }
        }
        return _LectureStats(
          total: lectures.length,
          completed: completed,
          processing: processing,
          failed: failed,
          draft: draft,
        );
      },
      loading: () => null,
      error: (_, _) => null,
    );

    if (lecturesAsync.hasError) {
      return Text(
        'Could not load lecture statistics',
        style: TextStyle(color: scheme.error),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Courses',
                value: courseCount != null ? '$courseCount' : '—',
                icon: Icons.school_outlined,
                scheme: scheme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Lectures',
                value: stats != null ? '${stats.total}' : '—',
                icon: Icons.mic_none_rounded,
                scheme: scheme,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Completed',
                value: stats != null ? '${stats.completed}' : '—',
                icon: Icons.check_circle_outline_rounded,
                scheme: scheme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Processing',
                value: stats != null ? '${stats.processing}' : '—',
                icon: Icons.hourglass_empty_rounded,
                scheme: scheme,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Drafts',
                value: stats != null ? '${stats.draft}' : '—',
                icon: Icons.edit_note_rounded,
                scheme: scheme,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Failed',
                value: stats != null ? '${stats.failed}' : '—',
                icon: Icons.error_outline_rounded,
                scheme: scheme,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _LectureStats {
  const _LectureStats({
    required this.total,
    required this.completed,
    required this.processing,
    required this.failed,
    required this.draft,
  });

  final int total;
  final int completed;
  final int processing;
  final int failed;
  final int draft;
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.scheme,
  });

  final String label;
  final String value;
  final IconData icon;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.primary.withValues(alpha: 0.14),
            ),
            child: Icon(icon, color: scheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
