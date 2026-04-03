import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../features/lectures/domain/entities/lecture.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final LectureStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    switch (status) {
      case LectureStatus.draft:
        return _pill(
          'Draft',
          scheme.surfaceContainerHighest,
          scheme.onSurfaceVariant,
        );
      case LectureStatus.processing:
        return Shimmer.fromColors(
          baseColor: scheme.primaryContainer,
          highlightColor: scheme.primary.withValues(alpha: 0.6),
          child: _pill(
            'Processing',
            scheme.primaryContainer,
            scheme.onPrimaryContainer,
          ),
        );
      case LectureStatus.completed:
        return _pill('Completed', Colors.green.shade100, Colors.green.shade900);
      case LectureStatus.failed:
        return _pill('Failed', Colors.red.shade100, Colors.red.shade900);
    }
  }

  Widget _pill(String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontWeight: FontWeight.w600),
      ),
    );
  }
}
