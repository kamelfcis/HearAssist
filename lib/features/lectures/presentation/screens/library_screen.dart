import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shell_frosted_app_bar.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../data/supabase_lecture_repository.dart';
import '../providers/lecture_controller.dart';
import '../widgets/delete_lecture_confirmation.dart';
import 'main_shell_screen.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final lectures = ref.watch(lecturesStreamProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: shellFrostedAppBar(
        context,
        title: 'Library',
        actions: [
          IconButton(
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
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
          Text(
            'Hi, ${user?.email?.split('@').first ?? 'Student'}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'All your lectures across courses.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 20),
          Text(
            'Lecture history',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          lectures.when(
            data: (items) {
              if (items.isEmpty) {
                return GlassCard(
                  child: Column(
                    children: [
                      const Icon(Icons.library_books_outlined, size: 42),
                      const SizedBox(height: 10),
                      Text(
                        'No lectures yet',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Use the mic button to record, or add a lecture from a course.',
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
                                      courseId: lecture.courseId,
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
}
