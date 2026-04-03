import 'dart:ui';

import 'package:flutter/material.dart';

/// App bar that reads well over [ShellAmbientBackground] / transparent scaffolds.
PreferredSizeWidget shellFrostedAppBar(
  BuildContext context, {
  required String title,
  List<Widget>? actions,
  Widget? titleWidget,
  Widget? leading,
}) {
  final scheme = Theme.of(context).colorScheme;
  return AppBar(
    leading: leading,
    automaticallyImplyLeading: leading == null,
    backgroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    flexibleSpace: ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface.withValues(alpha: 0.48),
            border: Border(
              bottom: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.22),
              ),
            ),
          ),
        ),
      ),
    ),
    title: titleWidget ?? Text(title),
    actions: actions,
  );
}
