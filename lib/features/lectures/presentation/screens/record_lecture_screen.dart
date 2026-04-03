import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../../core/services/audio_recorder_service.dart';
import '../providers/lecture_controller.dart';

class RecordLectureScreen extends ConsumerStatefulWidget {
  const RecordLectureScreen({super.key, this.courseId, this.lectureId});

  /// When set, the new recording is linked to this course (or finalized on [lectureId] draft).
  final String? courseId;

  /// Existing draft lecture row to attach audio to after stop.
  final String? lectureId;

  @override
  ConsumerState<RecordLectureScreen> createState() =>
      _RecordLectureScreenState();
}

class _RecordLectureScreenState extends ConsumerState<RecordLectureScreen> {
  final _recorder = AudioRecorderService();
  bool _isRecording = false;
  bool _isPaused = false;
  String? _path;
  int _elapsed = 0;
  StreamSubscription<int>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = _recorder.elapsedStream.listen((seconds) {
      if (mounted) setState(() => _elapsed = seconds);
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final uploadState = ref.watch(lectureUploadControllerProvider);

    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Record Lecture'),
            if (widget.lectureId != null)
              Text(
                'Finishing draft',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else if (widget.courseId != null)
              Text(
                'Will save under your course',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _format(_elapsed),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 24),
            _FakeWaveform(isActive: _isRecording && !_isPaused),
            const SizedBox(height: 24),
            if (uploadState.isUploading) ...[
              LinearProgressIndicator(value: uploadState.progress),
              const SizedBox(height: 8),
              const Text('Uploading and processing...'),
              const SizedBox(height: 20),
            ],
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              children: [
                FilledButton.icon(
                  onPressed: _isRecording
                      ? null
                      : () async {
                          _path = await _recorder.start();
                          setState(() {
                            _isRecording = true;
                            _isPaused = false;
                            _elapsed = 0;
                          });
                        },
                  icon: const Icon(Icons.fiber_manual_record_rounded),
                  label: const Text('Record'),
                ),
                OutlinedButton.icon(
                  onPressed: !_isRecording
                      ? null
                      : () async {
                          if (_isPaused) {
                            await _recorder.resume();
                          } else {
                            await _recorder.pause();
                          }
                          setState(() => _isPaused = !_isPaused);
                        },
                  icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
                  label: Text(_isPaused ? 'Resume' : 'Pause'),
                ),
                FilledButton.tonalIcon(
                  onPressed: !_isRecording || uploadState.isUploading
                      ? null
                      : () async {
                          final resultPath = await _recorder.stop();
                          setState(() => _isRecording = false);
                          if (resultPath == null && _path == null) return;
                          final lectureId = await ref
                              .read(lectureUploadControllerProvider.notifier)
                              .createAndUpload(
                                localFilePath: resultPath ?? _path!,
                                durationSeconds: _elapsed,
                                courseId: widget.courseId,
                                existingLectureId: widget.lectureId,
                              );
                          if (context.mounted) {
                            context.go(
                              '${AppRoutes.lectureDetails}/$lectureId',
                            );
                          }
                        },
                  icon: const Icon(Icons.stop_circle_outlined),
                  label: const Text('Stop'),
                ),
              ],
            ),
            if (uploadState.errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                uploadState.errorMessage!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _format(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _FakeWaveform extends StatefulWidget {
  const _FakeWaveform({required this.isActive});
  final bool isActive;

  @override
  State<_FakeWaveform> createState() => _FakeWaveformState();
}

class _FakeWaveformState extends State<_FakeWaveform> {
  late final Timer _timer;
  final _random = Random();
  List<double> bars = List<double>.generate(26, (_) => 0.2);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 180), (_) {
      if (!mounted) return;
      if (!widget.isActive) return;
      setState(() {
        bars = List<double>.generate(
          26,
          (_) => _random.nextDouble().clamp(0.15, 1),
        );
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: bars
            .map(
              (e) => Container(
                width: 6,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 100 * e,
                decoration: BoxDecoration(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
