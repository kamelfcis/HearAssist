import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/glass_card.dart';
import '../../../../shared/widgets/shell_frosted_app_bar.dart';
import '../providers/theme_mode_provider.dart';
import '../widgets/settings_ambient_backdrop.dart';
import '../widgets/settings_premium_header.dart';

class SettingsAppearanceScreen extends ConsumerWidget {
  const SettingsAppearanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeAsync = ref.watch(themeModeProvider);
    final scheme = Theme.of(context).colorScheme;
    final mode = themeAsync.value ?? ThemeMode.system;

    return SettingsAmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: shellFrostedAppBar(
          context,
          title: 'Appearance',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            const SettingsPremiumHeader(
              title: 'Look & feel',
              subtitle:
                  'Pick a theme that matches your study flow — or let the device decide.',
            ),
            const SizedBox(height: 22),
            GlassCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _ThemeChoiceTile(
                    title: 'System',
                    subtitle: 'Match device light or dark mode',
                    icon: Icons.brightness_auto_rounded,
                    selected: mode == ThemeMode.system,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setTheme(ThemeMode.system),
                  ),
                  Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.35),
                  ),
                  _ThemeChoiceTile(
                    title: 'Light',
                    subtitle: 'Always use light theme',
                    icon: Icons.light_mode_rounded,
                    selected: mode == ThemeMode.light,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setTheme(ThemeMode.light),
                  ),
                  Divider(
                    height: 1,
                    color: scheme.outlineVariant.withValues(alpha: 0.35),
                  ),
                  _ThemeChoiceTile(
                    title: 'Dark',
                    subtitle: 'Always use dark theme',
                    icon: Icons.dark_mode_rounded,
                    selected: mode == ThemeMode.dark,
                    onTap: () => ref
                        .read(themeModeProvider.notifier)
                        .setTheme(ThemeMode.dark),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _ThemePreviewStrip(scheme: scheme, mode: mode),
          ],
        ),
      ),
    );
  }
}

class _ThemePreviewStrip extends StatelessWidget {
  const _ThemePreviewStrip({
    required this.scheme,
    required this.mode,
  });

  final ColorScheme scheme;
  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Active',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  switch (mode) {
                    ThemeMode.system => 'Following system',
                    ThemeMode.light => 'Light mode',
                    ThemeMode.dark => 'Dark mode',
                  },
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  scheme.primary,
                  scheme.tertiary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              switch (mode) {
                ThemeMode.system => Icons.brightness_auto_rounded,
                ThemeMode.light => Icons.light_mode_rounded,
                ThemeMode.dark => Icons.dark_mode_rounded,
              },
              color: scheme.onPrimary,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChoiceTile extends StatelessWidget {
  const _ThemeChoiceTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: selected
                      ? LinearGradient(
                          colors: [
                            scheme.primary.withValues(alpha: 0.9),
                            scheme.tertiary.withValues(alpha: 0.85),
                          ],
                        )
                      : null,
                  color: selected
                      ? null
                      : scheme.surfaceContainerHighest
                          .withValues(alpha: 0.55),
                ),
                child: Icon(
                  icon,
                  color: selected ? scheme.onPrimary : scheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:
                          Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                    ),
                    Text(
                      subtitle,
                      style:
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: scheme.primary,
                  size: 26,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
