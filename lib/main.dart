import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'data/demo_actions.dart';
import 'design/branding.dart';
import 'design/design.dart';
import 'features/splash/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: PilotageApp()));
}

class PilotageApp extends ConsumerStatefulWidget {
  const PilotageApp({super.key});

  @override
  ConsumerState<PilotageApp> createState() => _PilotageAppState();
}

class _PilotageAppState extends ConsumerState<PilotageApp> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await ensureDemoData(ref);
      } catch (e, st) {
        debugPrint('Demo seed failed: $e\n$st');
      }
    });
  }

  void _onSplashFinished() {
    if (!_showSplash) return;
    setState(() => _showSplash = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppBranding.appName,
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: appRouter,
      builder: (context, child) {
        if (_showSplash) {
          return SplashScreen(onFinished: _onSplashFinished);
        }
        return child ?? const SizedBox.shrink();
      },
    );
  }
}
