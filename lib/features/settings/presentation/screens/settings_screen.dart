import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/navigation/app_routes.dart';
import '../../../auth/presentation/providers/auth_controller.dart';
import '../../../../shared/widgets/glass_card.dart';
import '../widgets/settings_ambient_backdrop.dart';
import '../widgets/settings_premium_header.dart';
import '../widgets/settings_premium_tile.dart';
import '../../../../shared/widgets/shell_frosted_app_bar.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will need to sign in again to use Hear Assist on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authControllerProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return SettingsAmbientBackdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: shellFrostedAppBar(
          context,
          title: 'Settings',
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.home);
              }
            },
          ),
        ),
        body: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SettingsPremiumHeader(
                    title: 'Settings',
                    subtitle:
                        'Tune themes, data, and your account — all in one calm place.',
                  ),
                  const SizedBox(height: 22),
                  GlassCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SettingsPremiumTile(
                          icon: Icons.palette_outlined,
                          title: 'Appearance',
                          subtitle: 'Theme, light, dark, or system',
                          onTap: () =>
                              context.push(AppRoutes.settingsAppearance),
                        ),
                        Divider(
                          height: 1,
                          indent: 78,
                          color:
                              scheme.outlineVariant.withValues(alpha: 0.35),
                        ),
                        SettingsPremiumTile(
                          icon: Icons.storage_rounded,
                          title: 'Data & storage',
                          subtitle: 'Clear lecture history',
                          onTap: () => context.push(AppRoutes.settingsData),
                        ),
                        Divider(
                          height: 1,
                          indent: 78,
                          color:
                              scheme.outlineVariant.withValues(alpha: 0.35),
                        ),
                        SettingsPremiumTile(
                          icon: Icons.person_outline_rounded,
                          title: 'Account',
                          subtitle: 'Log out or delete account',
                          onTap: () =>
                              context.push(AppRoutes.settingsAccount),
                        ),
                        Divider(
                          height: 1,
                          indent: 78,
                          color:
                              scheme.outlineVariant.withValues(alpha: 0.35),
                        ),
                        SettingsPremiumTile(
                          icon: Icons.info_outline_rounded,
                          title: 'About',
                          subtitle: 'Version, privacy, and project',
                          onTap: () => context.push(AppRoutes.settingsAbout),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Semantics(
                    button: true,
                    label: 'Log out',
                    child: OutlinedButton.icon(
                      onPressed: () => _confirmLogout(context, ref),
                      icon: Icon(
                        Icons.logout_rounded,
                        color: scheme.error,
                        size: 22,
                      ),
                      label: Text(
                        'Log out',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: scheme.error,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: scheme.error,
                        side: BorderSide(
                          color: scheme.error.withValues(alpha: 0.55),
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 20,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        backgroundColor:
                            scheme.errorContainer.withValues(alpha: 0.22),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      'Hear Assist',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: scheme.onSurfaceVariant
                                .withValues(alpha: 0.65),
                            letterSpacing: 0.8,
                          ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
