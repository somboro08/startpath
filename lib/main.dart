import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'data/demo_actions.dart';
import 'design/design.dart';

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

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pilotage',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      routerConfig: appRouter,
    );
  }
}
