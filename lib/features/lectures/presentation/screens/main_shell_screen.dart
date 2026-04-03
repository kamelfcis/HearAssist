import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../shared/widgets/shell_ambient_background.dart';
import '../../domain/entities/course.dart';
import '../providers/course_providers.dart';

const kShellBottomBarHeight = 64.0;

/// Record FAB sits above the bottom bar (not docked into it) so Home / Courses /
/// Library labels and taps are never covered.
class _RecordFabAboveBarLocation extends FloatingActionButtonLocation {
  const _RecordFabAboveBarLocation();

  static const double _gapAboveBar = 8;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final fabSize = scaffoldGeometry.floatingActionButtonSize;
    final viewWidth = scaffoldGeometry.scaffoldSize.width;
    final viewHeight = scaffoldGeometry.scaffoldSize.height;
    final bottomPadding = scaffoldGeometry.minViewPadding.bottom;

    final fabX = (viewWidth - fabSize.width) / 2;
    final barTop = viewHeight - bottomPadding - kShellBottomBarHeight;
    final fabY = barTop - _gapAboveBar - fabSize.height;

    return Offset(fabX, fabY);
  }

  @override
  String toString() => 'RecordFabAboveBarLocation';
}

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// Bottom inset: nav bar + space for the floating record control + safe area.
  static EdgeInsets bodyPadding(BuildContext context) {
    const fabReserve = 56.0;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return EdgeInsets.only(bottom: kShellBottomBarHeight + fabReserve + bottom + 16);
  }

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final idx = widget.navigationShell.currentIndex;

    return Scaffold(
      extendBody: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: ShellAmbientBackground(
              animation: _ambientController,
            ),
          ),
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: widget.navigationShell,
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: const _RecordFabAboveBarLocation(),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () => _onRecord(context, ref),
        elevation: 8,
        highlightElevation: 12,
        child: const Icon(Icons.mic_rounded, size: 32),
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomAppBar(
          height: kShellBottomBarHeight,
          padding: EdgeInsets.zero,
          elevation: 8,
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.94),
          child: Row(
            children: [
              Expanded(
                child: _ShellTab(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  selected: idx == 0,
                  onTap: () => widget.navigationShell.goBranch(
                    0,
                    initialLocation: idx != 0,
                  ),
                ),
              ),
              Expanded(
                child: _ShellTab(
                  icon: Icons.school_outlined,
                  label: 'Courses',
                  selected: idx == 1,
                  onTap: () => widget.navigationShell.goBranch(
                    1,
                    initialLocation: idx != 1,
                  ),
                ),
              ),
              Expanded(
                child: _ShellTab(
                  icon: Icons.library_books_outlined,
                  label: 'Library',
                  selected: idx == 2,
                  onTap: () => widget.navigationShell.goBranch(
                    2,
                    initialLocation: idx != 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onRecord(BuildContext context, WidgetRef ref) {
    if (widget.navigationShell.currentIndex == 2) {
      context.push(AppRoutes.recordLecture);
      return;
    }

    final path = GoRouterState.of(context).uri.path;
    final courseId = RegExp(r'^/courses/([^/]+)').firstMatch(path)?.group(1);
    if (courseId != null) {
      context.push(
        AppRoutes.recordLecture,
        extra: RecordLectureArgs(courseId: courseId),
      );
      return;
    }

    final coursesAsync = ref.read(coursesListProvider);
    final courses = coursesAsync.when(
      data: (v) => v,
      loading: () => <Course>[],
      error: (e, st) => <Course>[],
    );
    if (courses.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a course first, then record.')),
      );
      return;
    }
    if (courses.length == 1) {
      context.push(
        AppRoutes.recordLecture,
        extra: RecordLectureArgs(courseId: courses.single.id),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Text(
                  'Record in course',
                  style: Theme.of(ctx).textTheme.titleMedium,
                ),
              ),
              ...courses.map(
                (c) => ListTile(
                  title: Text(c.name),
                  subtitle: Text(c.code),
                  onTap: () {
                    Navigator.pop(ctx);
                    context.push(
                      AppRoutes.recordLecture,
                      extra: RecordLectureArgs(courseId: c.id),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ShellTab extends StatelessWidget {
  const _ShellTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
