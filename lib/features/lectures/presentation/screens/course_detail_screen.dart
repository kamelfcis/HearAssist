import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shell_frosted_app_bar.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../data/supabase_lecture_repository.dart';
import '../providers/course_providers.dart';
import '../providers/lecture_controller.dart';
import '../widgets/delete_lecture_confirmation.dart';
import 'main_shell_screen.dart';

class CourseDetailScreen extends ConsumerWidget {
  const CourseDetailScreen({required this.courseId, super.key});

  final String courseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courses = ref.watch(coursesListProvider);
    final lectures = ref.watch(lecturesForCourseStreamProvider(courseId));

    final courseName = courses.when(
      data: (list) {
        try {
          return list.firstWhere((c) => c.id == courseId).name;
        } catch (_) {
          return 'Course';
        }
      },
      loading: () => 'Course',
      error: (e, st) => 'Course',
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: shellFrostedAppBar(
        context,
        title: courseName,
        actions: [
          TextButton.icon(
            onPressed: () => _addDraftLecture(context, ref),
            icon: const Icon(Icons.note_add_outlined),
            label: const Text('Add lecture'),
          ),
        ],
      ),
      body: ListView(
        padding: MainShellScreen.bodyPadding(context).copyWith(
          left: 20,
          right: 20,
          top: 12,
        ),
        children: [
          lectures.when(
            data: (items) {
              if (items.isEmpty) {
                return GlassCard(
                  child: Column(
                    children: [
                      const Icon(Icons.mic_none_rounded, size: 42),
                      const SizedBox(height: 10),
                      Text(
                        'No lectures in this course',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Add a lecture to get a draft, then tap it to record. Or use the center mic to record directly.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: items
                    .map(
                      (lecture) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GlassCard(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => context.push(
                                    '${AppRoutes.lectureDetails}/${lecture.id}',
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              lecture.title,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleMedium,
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              DateFormat.yMMMd()
                                                  .add_jm()
                                                  .format(lecture.createdAt),
                                              style: TextStyle(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      StatusBadge(lecture.status),
                                    ],
                                  ),
                                ),
                              ),
                              PopupMenuButton<String>(
                                icon: Icon(
                                  Icons.more_vert_rounded,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                                onSelected: (value) async {
                                  if (value != 'delete') return;
                                  final confirmed =
                                      await showDeleteLectureConfirmation(
                                    context,
                                    lectureTitle: lecture.title,
                                  );
                                  if (!context.mounted) return;
                                  if (!confirmed) return;
                                  try {
                                    await ref
                                        .read(lectureRepositoryProvider)
                                        .deleteLecture(lecture.id);
                                    refreshLectureListProviders(
                                      ref,
                                      courseId: courseId,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Lecture deleted'),
                                        ),
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Could not delete: $e'),
                                        ),
                                      );
                                    }
                                  }
                                },
                                itemBuilder: (ctx) => [
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_outline_rounded,
                                          color: Theme.of(ctx).colorScheme.error,
                                          size: 22,
                                        ),
                                        const SizedBox(width: 10),
                                        const Text('Delete'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) =>
                GlassCard(child: Text('Failed loading lectures: $e')),
          ),
        ],
      ),
    );
  }

  Future<void> _addDraftLecture(BuildContext context, WidgetRef ref) async {
    final title = await showDialog<String?>(
      context: context,
      builder: (ctx) => const _NewLectureTitleDialog(),
    );

    if (!context.mounted) return;
    if (title == null || title.trim().isEmpty) return;

    final trimmed = title.trim();
    final id = const Uuid().v4();
    try {
      await ref.read(lectureRepositoryProvider).createDraftLecture(
            lectureId: id,
            title: trimmed,
            courseId: courseId,
          );
      refreshLectureListProviders(ref, courseId: courseId);
      if (context.mounted) {
        context.push('${AppRoutes.lectureDetails}/$id');
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not create lecture: $e')),
        );
      }
    }
  }
}

/// Owns [TextEditingController] so it is disposed only after the route is gone
/// (avoids `_dependents.isEmpty` when canceling the dialog).
class _NewLectureTitleDialog extends StatefulWidget {
  const _NewLectureTitleDialog();

  @override
  State<_NewLectureTitleDialog> createState() => _NewLectureTitleDialogState();
}

class _NewLectureTitleDialogState extends State<_NewLectureTitleDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New lecture'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Title',
          hintText: 'e.g. Week 3 — Thermodynamics',
        ),
        autofocus: true,
        onSubmitted: (value) {
          if (value.trim().isEmpty) return;
          Navigator.pop(context, value.trim());
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final t = _controller.text.trim();
            if (t.isEmpty) return;
            Navigator.pop(context, t);
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}
