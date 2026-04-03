import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/services/supabase_service.dart';
import '../../data/supabase_lecture_repository.dart';
import '../../domain/entities/lecture.dart';
import '../providers/lecture_controller.dart';
import '../widgets/delete_lecture_confirmation.dart';

class LectureDetailsScreen extends ConsumerStatefulWidget {
  const LectureDetailsScreen({required this.lectureId, super.key});
  final String lectureId;

  @override
  ConsumerState<LectureDetailsScreen> createState() =>
      _LectureDetailsScreenState();
}

class _LectureDetailsScreenState extends ConsumerState<LectureDetailsScreen> {
  final _player = AudioPlayer();
  bool _playing = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _confirmAndDeleteLecture(Lecture lecture) async {
    final ok = await showDeleteLectureConfirmation(
      context,
      lectureTitle: lecture.title,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(lectureRepositoryProvider).deleteLecture(lecture.id);
      ref.invalidate(lectureDetailProvider(lecture.id));
      refreshLectureListProviders(
        ref,
        courseId: lecture.courseId,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lecture deleted')),
      );
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lectureAsync = ref.watch(lectureDetailProvider(widget.lectureId));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lecture Details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back',
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRoutes.library);
            }
          },
        ),
        actions: [
          lectureAsync.maybeWhen(
            data: (lecture) => IconButton(
              tooltip: 'Delete lecture',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _confirmAndDeleteLecture(lecture),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: lectureAsync.when(
        data: (lecture) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              lecture.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            if (lecture.isDraft) ...[
              _draftRecordCard(context, lecture),
              const SizedBox(height: 16),
            ] else
              _audioSection(context, ref, lecture),
            const SizedBox(height: 16),
            ExpansionTile(
              title: const Text('Summary'),
              initiallyExpanded: true,
              childrenPadding: const EdgeInsets.all(16),
              children: [
                Text(lecture.summary ?? 'Summary is still being generated.'),
                if (lecture.bulletPoints.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  ...lecture.bulletPoints.map((e) => Text('• $e')),
                ],
                if (lecture.keyConcepts.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: lecture.keyConcepts
                        .map((e) => Chip(label: Text(e)))
                        .toList(),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            Text('Transcript', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            SelectableText(lecture.transcript ?? 'Transcript is processing.'),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: lecture.wordUrl == null
                        ? null
                        : () {
                            final url = lecture.wordUrl!;
                            SharePlus.instance.share(
                              ShareParams(text: 'Lecture doc: $url'),
                            );
                          },
                    icon: const Icon(Icons.download_outlined),
                    label: const Text('Download Word'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(
                        text: lecture.summary ?? 'Hear Assist lecture summary',
                      ),
                    ),
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Unable to load lecture: $e')),
      ),
    );
  }

  Widget _draftRecordCard(BuildContext context, Lecture lecture) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.recordLecture,
          extra: RecordLectureArgs(
            courseId: lecture.courseId,
            lectureId: lecture.id,
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                scheme.primary,
                scheme.tertiary,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Row(
              children: [
                Icon(Icons.mic_rounded, size: 40, color: scheme.onPrimary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Record audio',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap to capture this lecture. Processing starts after you stop.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: scheme.onPrimary.withValues(alpha: 0.9),
                            ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: scheme.onPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _audioSection(
    BuildContext context,
    WidgetRef ref,
    Lecture lecture,
  ) {
    if (lecture.audioUrl == null || lecture.audioUrl!.isEmpty) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.audio_file_outlined),
          title: const Text('No audio yet'),
          subtitle: const Text('Record from the card above when ready.'),
        ),
      );
    }
    return Card(
      child: ListTile(
        leading: Icon(
          _playing ? Icons.pause_circle_filled : Icons.play_circle_fill,
        ),
        title: const Text('Audio Playback'),
        subtitle: const Text('Play recorded lecture'),
        onTap: () async {
          final storagePath = lecture.audioUrl!.replaceFirst('lectures/', '');
          final signedUrl = await ref
              .read(supabaseClientProvider)
              .storage
              .from('lectures')
              .createSignedUrl(storagePath, 600);
          if (_playing) {
            await _player.pause();
          } else {
            await _player.play(UrlSource(signedUrl));
          }
          if (mounted) setState(() => _playing = !_playing);
        },
      ),
    );
  }
}
