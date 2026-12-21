import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_strings.dart';
import '../../data/demo_actions.dart';
import '../../data/repositories/memory_repositories.dart';
import '../../design/design.dart';
import '../../features/design/design_screen.dart';
import '../../features/motion/motion_screen.dart';
import '../../features/shell/shell_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/projects/project_home_screen.dart';

/// Entry: liste des projets SQLite. Demo seed only under /dev.
final appRouter = GoRouter(
  initialLocation: '/projects',
  routes: [
    GoRoute(
      path: '/projects',
      builder: (context, state) => const ProjectHomeScreen(),
    ),
    GoRoute(
      path: '/dev',
      builder: (context, state) => const DevHubScreen(),
    ),
    GoRoute(
      path: '/design',
      builder: (context, state) => const DesignScreen(),
    ),
    GoRoute(
      path: '/motion',
      builder: (context, state) => const MotionScreen(),
    ),
    GoRoute(
      path: '/shell',
      builder: (context, state) => const ShellScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) =>
          const ShellScreen(initialTabId: 'home', initialTabLabel: 'Accueil'),
    ),
    GoRoute(
      path: '/roadmap',
      builder: (context, state) => const ShellScreen(
          initialTabId: 'roadmap', initialTabLabel: 'Feuille de route'),
    ),
    GoRoute(
      path: '/workshops',
      builder: (context, state) => const ShellScreen(
          initialTabId: 'workshops', initialTabLabel: 'Ateliers'),
    ),
    GoRoute(
      path: '/documents',
      builder: (context, state) => const ShellScreen(
          initialTabId: 'documents', initialTabLabel: 'Documents'),
    ),
    GoRoute(
      path: '/journal',
      builder: (context, state) =>
          const ShellScreen(initialTabId: 'journal', initialTabLabel: 'Journal'),
    ),
    GoRoute(
      path: '/team',
      builder: (context, state) =>
          const ShellScreen(initialTabId: 'team', initialTabLabel: 'Equipe'),
    ),
    GoRoute(
      path: '/finances',
      builder: (context, state) => const ShellScreen(
          initialTabId: 'finances', initialTabLabel: 'Finances'),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const ShellScreen(
          initialTabId: 'settings', initialTabLabel: 'Parametres'),
    ),
  ],
);

class DevHubScreen extends ConsumerStatefulWidget {
  const DevHubScreen({super.key});

  @override
  ConsumerState<DevHubScreen> createState() => _DevHubScreenState();
}

class _DevHubScreenState extends ConsumerState<DevHubScreen> {
  String _status = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ensureDemoData(ref);
      if (mounted) setState(() => _status = _summary());
    });
  }

  String _summary() {
    final store = ref.read(memoryStoreProvider);
    final p = store.project;
    if (p == null) return 'Memoire vide (demo)';
    return '${p.name} · ${store.members.length} membres · '
        '${store.stages.length} etapes · ${store.tasks.length} taches';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.contentSurface,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(AppStrings.appName, style: AppText.display),
                const SizedBox(height: AppSpace.sm),
                Text(
                  'Debug · demo memoire (pas SQLite)',
                  style: AppText.body.copyWith(color: AppColors.ink500),
                ),
                const SizedBox(height: AppSpace.md),
                if (_status.isNotEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpace.md),
                    decoration: BoxDecoration(
                      color: AppColors.ink50,
                      border: Border.all(color: AppColors.ink200),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(_status, style: AppText.chrome),
                  ),
                const SizedBox(height: AppSpace.xl),
                _btn(context, 'Projets (SQLite)', '/projects'),
                _btn(context, 'Application', '/shell'),
                _btn(context, 'Onboarding', '/onboarding'),
                _btn(context, 'Design system', '/design'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _btn(BuildContext context, String label, String path) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => context.go(path),
          child: Text(label),
        ),
      ),
    );
  }
}
