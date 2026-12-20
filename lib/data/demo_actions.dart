import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import 'demo_seed.dart';
import 'repositories/memory_repositories.dart';

/// Dev-only actions: reload demo data / clear database.
final demoSeedProvider = Provider<DemoSeed>((ref) {
  return DemoSeed(
    ref.watch(memoryStoreProvider),
    ref.watch(_clockForSeedProvider),
  );
});

final _clockForSeedProvider = Provider<Clock>((ref) => const SystemClock());

/// Call once at app start in debug to load AgriLink.
Future<void> ensureDemoData(WidgetRef ref) async {
  final store = ref.read(memoryStoreProvider);
  if (store.project == null) {
    await ref.read(demoSeedProvider).seed();
  }
}

Future<void> reloadDemoData(WidgetRef ref) async {
  await ref.read(demoSeedProvider).seed();
}

Future<void> clearDemoData(WidgetRef ref) async {
  await ref.read(demoSeedProvider).clear();
}
