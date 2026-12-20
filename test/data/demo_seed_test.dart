import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/core/clock.dart';
import 'package:pilotage/data/demo_seed.dart';
import 'package:pilotage/data/repositories/memory_repositories.dart';
import 'package:pilotage/domain/enums/enums.dart';

void main() {
  late MemoryStore store;
  late FakeClock clock;
  late DemoSeed seed;

  setUp(() {
    store = MemoryStore();
    clock = FakeClock(DateTime(2026, 12, 19));
    seed = DemoSeed(store, clock);
  });

  tearDown(() {
    store.dispose();
  });

  test('seed creates AgriLink project with expected counts', () async {
    await seed.seed();

    expect(store.project, isNotNull);
    expect(store.project!.name, 'AgriLink');
    expect(store.project!.currentStageId, DemoSeed.stageIds[2]);

    expect(store.members.length, 4);
    expect(store.members.values.where((m) => m.isOnPause).length, 1);

    expect(store.stages.length, 6);
    expect(
      store.stages[DemoSeed.stageIds[2]]!.status,
      StageStatus.inProgress,
    );

    expect(store.tasks.length, 25);
    expect(
      store.tasks.values.where((t) => t.status == TaskStatus.blocked).length,
      greaterThanOrEqualTo(1),
    );

    expect(store.needs.length, greaterThanOrEqualTo(20));
    expect(store.proofs.length, 12);
    expect(store.documents.length, 8);
    expect(store.initiatives.length, 3);
    expect(store.contacts.length, 10);
    expect(store.bmcVersions.length, 2);
    expect(store.journal.length, greaterThanOrEqualTo(20));
  });

  test('clear empties the store', () async {
    await seed.seed();
    await seed.clear();
    expect(store.project, isNull);
    expect(store.members, isEmpty);
    expect(store.tasks, isEmpty);
    expect(store.journal, isEmpty);
  });

  test('commitments exist for current week', () async {
    await seed.seed();
    final weekKey = startOfWeek(clock.now())
        .toIso8601String()
        .substring(0, 10);
    expect(store.commitments.containsKey('mem_lea|$weekKey'), true);
    expect(store.commitments.containsKey('mem_sam|$weekKey'), true);
  });

  test('member hours match prompt', () async {
    await seed.seed();
    final hours = store.members.values.map((m) => m.weeklyHours).toSet();
    expect(hours, containsAll([3, 5, 8, 10]));
  });
}
