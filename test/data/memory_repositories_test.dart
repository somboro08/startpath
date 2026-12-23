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

  test('memory journal repository isolates entries by project', () async {
    final store = MemoryStore();
    addTearDown(store.dispose);
    final repository = MemoryJournalRepository(store);
    final now = DateTime.utc(2026, 12, 22);
    final first = JournalEntry(
      id: 'journal-a', projectId: 'a', kind: JournalKind.decision,
      title: 'A', summary: '', occurredAt: now,
    );
    final second = JournalEntry(
      id: 'journal-b', projectId: 'b', kind: JournalKind.decision,
      title: 'B', summary: '', occurredAt: now,
    );
    await repository.add(first);
    await repository.add(second);

    expect(await repository.watchByProject('a').first, [first]);
    expect(await repository.watchByProject('b').first, [second]);
  });

  test('memory repositories isolate contacts, documents, pitches and dossiers', () async {
    final store = MemoryStore();
    addTearDown(store.dispose);
    final now = DateTime.utc(2026, 12, 22);
    final contacts = MemoryContactRepository(store);
    final documents = MemoryDocumentRepository(store);
    final pitches = MemoryPitchRepository(store);
    final dossiers = MemoryDossierRepository(store);

    await contacts.save(Contact(id: 'contact-a', projectId: 'a', name: 'A', status: ContactStatus.engaged));
    await contacts.save(Contact(id: 'contact-b', projectId: 'b', name: 'B', status: ContactStatus.engaged));
    await documents.save(Document(id: 'doc-a', projectId: 'a', name: 'A', kind: 'pdf', versions: const [], recipients: const [], createdBy: 'test'));
    await documents.save(Document(id: 'doc-b', projectId: 'b', name: 'B', kind: 'pdf', versions: const [], recipients: const [], createdBy: 'test'));
    await pitches.save(Pitch(id: 'pitch-a', projectId: 'a', kind: PitchKind.jury, durationSeconds: 90, versions: const []));
    await pitches.save(Pitch(id: 'pitch-b', projectId: 'b', kind: PitchKind.jury, durationSeconds: 90, versions: const []));
    await dossiers.save(Dossier(id: 'dossier-a', projectId: 'a', kind: DossierKind.grant, targetName: 'A', deadline: now, sections: const {}, sourceEntries: const []));
    await dossiers.save(Dossier(id: 'dossier-b', projectId: 'b', kind: DossierKind.grant, targetName: 'B', deadline: now, sections: const {}, sourceEntries: const []));

    expect((await contacts.watchByProject('a').first).map((v) => v.id), ['contact-a']);
    expect((await documents.watchByProject('a').first).map((v) => v.id), ['doc-a']);
    expect((await pitches.watchByProject('a').first).map((v) => v.id), ['pitch-a']);
    expect((await dossiers.watchByProject('a').first).map((v) => v.id), ['dossier-a']);
  });
}
