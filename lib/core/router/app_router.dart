import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/demo_actions.dart';
import '../../data/providers.dart';
import '../../data/repositories/memory_repositories.dart';
import '../../design/design.dart';
import '../../features/design/design_screen.dart';
import '../../features/motion/motion_screen.dart';
import '../../features/shell/shell_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../l10n/app_strings.dart';

/// Placeholder screens for the six main spaces (filled by later prompts).
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.contentSurface,
      body: Center(
        child: Text(title, style: AppText.title),
      ),
    );
  }
}

final appRouter = GoRouter(
  initialLocation: '/dev',
  routes: [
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
          const PlaceholderScreen(title: AppStrings.home),
    ),
    GoRoute(
      path: '/roadmap',
      builder: (context, state) =>
          const PlaceholderScreen(title: AppStrings.roadmap),
    ),
    GoRoute(
      path: '/workshops',
      builder: (context, state) =>
          const PlaceholderScreen(title: AppStrings.workshops),
    ),
    GoRoute(
      path: '/documents',
      builder: (context, state) =>
          const PlaceholderScreen(title: AppStrings.documents),
    ),
    GoRoute(
      path: '/journal',
      builder: (context, state) =>
          const PlaceholderScreen(title: AppStrings.journal),
    ),
    GoRoute(
      path: '/team',
      builder: (context, state) =>
          const PlaceholderScreen(title: AppStrings.team),
    ),
    GoRoute(
      path: '/finances',
      builder: (context, state) =>
          const PlaceholderScreen(title: AppStrings.finances),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) =>
          const PlaceholderScreen(title: AppStrings.settings),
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
    if (p == null) return 'Base vide';
    return '${p.name} · ${store.members.length} membres · '
        '${store.stages.length} étapes · ${store.tasks.length} tâches · '
        '${store.journal.length} entrées journal';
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
                  'Debug · données de démonstration',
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
                _btn(context, 'Design system', '/design'),
                _btn(context, 'Motion system', '/motion'),
                const SizedBox(height: AppSpace.lg),
                _btn(context, AppStrings.home, '/home'),
                _btn(context, AppStrings.roadmap, '/roadmap'),
                _btn(context, AppStrings.workshops, '/workshops'),
                _btn(context, AppStrings.documents, '/documents'),
                _btn(context, AppStrings.journal, '/journal'),
                _btn(context, AppStrings.team, '/team'),
                const SizedBox(height: AppSpace.xl),
                Text('Données de démo', style: AppText.heading),
                const SizedBox(height: AppSpace.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () async {
                      await reloadDemoData(ref);
                      setState(() => _status = _summary());
                    },
                    child: const Text('Recharger les données de démonstration'),
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () async {
                      await clearDemoData(ref);
                      setState(() => _status = _summary());
                    },
                    child: const Text('Vider la base'),
                  ),
                ),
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
