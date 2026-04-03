import 'package:flutter/material.dart';

enum CourseSheetMode { add, edit }

class PremiumCourseSheetValues {
  PremiumCourseSheetValues({
    required this.name,
    required this.professor,
    required this.semester,
  });

  final String name;
  final String professor;
  final String semester;
}

/// Premium bottom sheet: add or edit course (code is read-only when editing).
///
/// Controllers live in [State.dispose] so drag-dismiss / cancel never disposes
/// them while [TextField]s are still mounted (`_dependents.isEmpty`).
Future<PremiumCourseSheetValues?> showPremiumCourseSheetWithValues(
  BuildContext context, {
  CourseSheetMode mode = CourseSheetMode.add,
  String? initialName,
  String? initialProfessor,
  String? initialSemester,
  String? readOnlyCode,
}) {
  return showModalBottomSheet<PremiumCourseSheetValues?>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    barrierColor: Colors.black54,
    backgroundColor: Colors.transparent,
    showDragHandle: false,
    elevation: 12,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: _PremiumCourseSheet(
        mode: mode,
        readOnlyCode: readOnlyCode,
        initialName: initialName ?? '',
        initialProfessor: initialProfessor ?? '',
        initialSemester: initialSemester ?? '',
      ),
    ),
  );
}

class _PremiumCourseSheet extends StatefulWidget {
  const _PremiumCourseSheet({
    required this.mode,
    required this.initialName,
    required this.initialProfessor,
    required this.initialSemester,
    this.readOnlyCode,
  });

  final CourseSheetMode mode;
  final String initialName;
  final String initialProfessor;
  final String initialSemester;
  final String? readOnlyCode;

  @override
  State<_PremiumCourseSheet> createState() => _PremiumCourseSheetState();
}

class _PremiumCourseSheetState extends State<_PremiumCourseSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _profCtrl;
  late final TextEditingController _semCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.initialName);
    _profCtrl = TextEditingController(text: widget.initialProfessor);
    _semCtrl = TextEditingController(text: widget.initialSemester);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _profCtrl.dispose();
    _semCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    Navigator.pop(
      context,
      PremiumCourseSheetValues(
        name: name,
        professor: _profCtrl.text.trim(),
        semester: _semCtrl.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isEdit = widget.mode == CourseSheetMode.edit;
    final bottomPad = MediaQuery.paddingOf(context).bottom + 20;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.35),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: scheme.surfaceContainerHigh,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(22, 12, 22, 22 + bottomPad),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [scheme.primary, scheme.tertiary],
                      ),
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: scheme.primary.withValues(alpha: 0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(
                      isEdit ? Icons.edit_rounded : Icons.add_rounded,
                      color: scheme.onPrimary,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEdit ? 'Edit course' : 'New course',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isEdit
                              ? 'Update details anytime.'
                              : 'Course code is assigned automatically for you.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (widget.readOnlyCode != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.tag_rounded,
                        size: 20,
                        color: scheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 10),
                      Text('Course code ', style: theme.textTheme.labelLarge),
                      Text(
                        widget.readOnlyCode!,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              TextField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Course name',
                  hintText: 'e.g. Advanced Algorithms',
                  prefixIcon: const Icon(Icons.menu_book_rounded),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _profCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Professor (optional)',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _semCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Semester (optional)',
                  hintText: 'e.g. Fall 2026',
                  prefixIcon: const Icon(Icons.calendar_month_rounded),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(height: 26),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context, null),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(isEdit ? 'Save changes' : 'Create course'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
