import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/data/repositories/memory_repositories.dart';
import 'package:pilotage/domain/entities/entities.dart';
import 'package:pilotage/domain/enums/enums.dart';

void main() {
  test('memory transaction repository isolates projects and keeps legacy rows unassigned', () async {
    final store = MemoryStore();
    addTearDown(store.dispose);
    final repository = MemoryTransactionRepository(store);
    final now = DateTime.utc(2026, 12, 22);

    final first = Transaction(
      id: 'tx-a',
      projectId: 'project-a',
      kind: TransactionKind.income,
      amountMinor: 10000,
      currency: 'XOF',
      occurredAt: now,
    );
    final second = Transaction(
      id: 'tx-b',
      projectId: 'project-b',
      kind: TransactionKind.expense,
      amountMinor: 5000,
      currency: 'XOF',
      occurredAt: now,
    );
    final legacy = Transaction(
      id: 'tx-legacy',
      kind: TransactionKind.expense,
      amountMinor: 1000,
      currency: 'XOF',
      occurredAt: now,
    );

    await repository.save(first);
    await repository.save(second);
    await repository.save(legacy);

    expect(await repository.watchByProject('project-a').first, [first]);
    expect(await repository.watchByProject('project-b').first, [second]);
    expect(await repository.watchAll().first, containsAll([first, second, legacy]));
  });
}
