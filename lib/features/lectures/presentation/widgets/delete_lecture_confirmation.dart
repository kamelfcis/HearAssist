import 'package:flutter/material.dart';

/// Returns true if the user confirms permanent deletion.
Future<bool> showDeleteLectureConfirmation(
  BuildContext context, {
  required String lectureTitle,
}) async {
  final scheme = Theme.of(context).colorScheme;
  final displayTitle = lectureTitle.length > 72
      ? '${lectureTitle.substring(0, 69)}…'
      : lectureTitle;
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: scheme.error, size: 36),
      title: const Text('Delete lecture?'),
      content: Text(
        '“$displayTitle” and its audio, transcript, and notes will be removed. This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: scheme.error,
            foregroundColor: scheme.onError,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}
