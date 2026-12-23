import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';

import 'package:flutter_test/flutter_test.dart';

import 'package:pilotage/data/local/drift_repositories.dart';
import 'package:pilotage/data/local/local_database.dart';
import 'package:pilotage/domain/entities/entities.dart';
import 'package:pilotage/domain/enums/enums.dart';

void main() {
  late LocalDatabase database;

  setUp(() {
    database = LocalDatabase.forTesting();
  });

  tearDown(() async {
    await database.close();
  });

  test('project survives repository re-instantiation against same database', () async {
    final project = Project(
      id: 'project-1',
      name: 'Projet test',
      problem: 'Problème vérifiable',
      targetAudience: 'Utilisateurs pilotes',
      currentStageId: 'stage-1',
      createdAt: DateTime.utc(2026, 12, 20),
    );

    await DriftProjectRepository(database).save(project);

    final restartedRepository = DriftProjectRepository(database);
    expect(await restartedRepository.getCurrent(), project);
    expect(await restartedRepository.watchCurrent().first, project);
  });

  test('project catalog remains visible when no current marker exists', () async {
    final repository = DriftProjectRepository(database);
    final older = Project(
      id: 'project-older',
      name: 'Ancien projet',
      problem: '',
      targetAudience: '',
      currentStageId: 'stage-older',
      createdAt: DateTime.utc(2026, 12, 1),
    );
    final newer = Project(
      id: 'project-newer',
      name: 'Projet récent',
      problem: '',
      targetAudience: '',
      currentStageId: 'stage-newer',
      createdAt: DateTime.utc(2026, 12, 20),
    );

    await repository.save(older, makeCurrent: false);
    await repository.save(newer, makeCurrent: false);

    expect((await repository.watchAll().first).map((p) => p.id),
        ['project-newer', 'project-older']);
    expect(await repository.watchCurrent().first, newer);

    await repository.setCurrent(older.id);
    expect(await repository.watchCurrent().first, older);
    expect((await repository.watchAll().first).length, 2);
  });

  test('typed repositories preserve enums, dates and nested values', () async {
    final members = DriftMemberRepository(database);
    final member = Member(
      id: 'member-1',
      projectId: 'project-1',
      name: 'Membre',
      email: 'membre@example.test',
      role: 'Coordination',
      weeklyHours: 8,
      pause: MemberPause(
        start: DateTime.utc(2026, 12, 1),
        expectedReturn: DateTime.utc(2026, 12, 15),
        reason: 'Pause planifiée',
      ),
    );
    await members.save(member);
    expect(await members.get(member.id), member);

    final tasks = DriftTaskRepository(database);
    final task = Task(
      id: 'task-1',
      stageId: 'stage-1',
      title: 'Tester la persistance',
      status: TaskStatus.inProgress,
      origin: TaskOrigin.created,
      assigneeId: member.id,
      weekStart: DateTime.utc(2026, 12, 14),
      blockedReason: null,
    );
    await tasks.save(task);
    expect(await tasks.get(task.id), task);
    expect(await tasks.listByStage('stage-1'), [task]);
  });

  test('initiative watchAll emits updates after status changes', () async {
    final repository = DriftInitiativeRepository(database);
    final initiative = Initiative(
      id: 'initiative-live',
      stageId: 'stage-live',
      kind: InitiativeKind.organize,
      title: 'Atelier de cadrage',
      status: InitiativeStatus.preparation,
    );

    await repository.save(initiative);
    final changes = StreamIterator(repository.watchAll());
    expect(await changes.moveNext(), isTrue);
    expect(changes.current, [initiative]);

    final updated = initiative.copyWith(status: InitiativeStatus.inProgress);
    final nextEmission = changes.moveNext();
    await repository.save(updated);

    expect(await nextEmission, isTrue);
    expect(changes.current, [updated]);
    await changes.cancel();
  });

  test('deletions create sync tombstones and hide records from reads', () async {
    final repository = DriftContactRepository(database);
    final contact = Contact(
      id: 'contact-1',
      name: 'Contact',
      status: ContactStatus.contacted,
    );
    await repository.save(contact);
    await repository.delete(contact.id);

    expect(await repository.get(contact.id), isNull);
    expect(await repository.watchAll().first, isEmpty);

    final pending = await database.pendingRecords();
    expect(pending.any((row) =>
        row.entityType == 'contact' &&
        row.id == contact.id &&
        row.deletedAt != null), isTrue);
  });

  test('transactions remain isolated between projects in Drift', () async {
    final repository = DriftTransactionRepository(database);
    final now = DateTime.utc(2026, 12, 22);

    final first = Transaction(
      id: 'tx-project-a',
      projectId: 'project-a',
      kind: TransactionKind.income,
      amountMinor: 15000,
      currency: 'XOF',
      occurredAt: now,
    );
    final second = Transaction(
      id: 'tx-project-b',
      projectId: 'project-b',
      kind: TransactionKind.expense,
      amountMinor: 5000,
      currency: 'XOF',
      occurredAt: now,
    );
    final legacy = Transaction(
      id: 'tx-unassigned',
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

  test('journal entries are isolated by project and legacy entries stay unassigned', () async {
    final repository = DriftJournalRepository(database);
    final now = DateTime.utc(2026, 12, 22);
    final first = JournalEntry(
      id: 'journal-a', projectId: 'a', kind: JournalKind.decision,
      title: 'Décision A', summary: '', occurredAt: now,
    );
    final second = JournalEntry(
      id: 'journal-b', projectId: 'b', kind: JournalKind.decision,
      title: 'Décision B', summary: '', occurredAt: now,
    );
    final legacy = JournalEntry(
      id: 'journal-legacy', kind: JournalKind.decision,
      title: 'Ancienne entrée', summary: '', occurredAt: now,
    );

    await repository.add(first);
    await repository.add(second);
    await repository.add(legacy);

    expect(await repository.watchByProject('a').first, [first]);
    expect(await repository.watchByProject('b').first, [second]);
    expect(await repository.watchAll().first, containsAll([first, second, legacy]));
  });

  test('contacts, documents, pitches and dossiers are isolated by project', () async {
    final now = DateTime.utc(2026, 12, 22);
    final contactRepo = DriftContactRepository(database);
    final documentRepo = DriftDocumentRepository(database);
    final pitchRepo = DriftPitchRepository(database);
    final dossierRepo = DriftDossierRepository(database);

    await contactRepo.save(Contact(id: 'contact-a', projectId: 'a', name: 'A', status: ContactStatus.engaged));
    await contactRepo.save(Contact(id: 'contact-b', projectId: 'b', name: 'B', status: ContactStatus.engaged));
    await documentRepo.save(Document(id: 'doc-a', projectId: 'a', name: 'A', kind: 'pdf', versions: const [], recipients: const [], createdBy: 'test'));
    await documentRepo.save(Document(id: 'doc-b', projectId: 'b', name: 'B', kind: 'pdf', versions: const [], recipients: const [], createdBy: 'test'));
    await pitchRepo.save(Pitch(id: 'pitch-a', projectId: 'a', kind: PitchKind.jury, durationSeconds: 90, versions: const []));
    await pitchRepo.save(Pitch(id: 'pitch-b', projectId: 'b', kind: PitchKind.jury, durationSeconds: 90, versions: const []));
    await dossierRepo.save(Dossier(id: 'dossier-a', projectId: 'a', kind: DossierKind.grant, targetName: 'A', deadline: now, sections: const {}, sourceEntries: const []));
    await dossierRepo.save(Dossier(id: 'dossier-b', projectId: 'b', kind: DossierKind.grant, targetName: 'B', deadline: now, sections: const {}, sourceEntries: const []));

    expect((await contactRepo.watchByProject('a').first).map((v) => v.id), ['contact-a']);
    expect((await documentRepo.watchByProject('a').first).map((v) => v.id), ['doc-a']);
    expect((await pitchRepo.watchByProject('a').first).map((v) => v.id), ['pitch-a']);
    expect((await dossierRepo.watchByProject('a').first).map((v) => v.id), ['dossier-a']);
    expect((await contactRepo.watchByProject('b').first).map((v) => v.id), ['contact-b']);
    expect((await documentRepo.watchByProject('b').first).map((v) => v.id), ['doc-b']);
    expect((await pitchRepo.watchByProject('b').first).map((v) => v.id), ['pitch-b']);
    expect((await dossierRepo.watchByProject('b').first).map((v) => v.id), ['dossier-b']);
  });

  test('project-owned records survive closing and reopening a SQLite file', () async {
    final directory = await Directory.systemTemp.createTemp('pilota-db-reopen-');
    final file = File('${directory.path}/pilota.sqlite');
    var fileDatabase = LocalDatabase(NativeDatabase(file));

    try {
      final project = Project(
        id: 'persisted-project',
        name: 'Persistant',
        problem: 'Test de réouverture',
        targetAudience: 'Équipe',
        currentStageId: 'stage-1',
        createdAt: DateTime.utc(2026, 12, 22),
      );
      await DriftProjectRepository(fileDatabase).save(project);
      await DriftTransactionRepository(fileDatabase).save(Transaction(
        id: 'persisted-transaction',
        projectId: project.id,
        kind: TransactionKind.income,
        amountMinor: 42000,
        currency: 'XOF',
        occurredAt: DateTime.utc(2026, 12, 22),
      ));
      await DriftJournalRepository(fileDatabase).add(JournalEntry(
        id: 'persisted-journal',
        projectId: project.id,
        kind: JournalKind.decision,
        title: 'Décision persistée',
        summary: 'Test de réouverture',
        occurredAt: DateTime.utc(2026, 12, 22),
      ));
      await fileDatabase.close();

      fileDatabase = LocalDatabase(NativeDatabase(file));
      expect(await DriftProjectRepository(fileDatabase).getCurrent(), project);
      expect(
        (await DriftTransactionRepository(fileDatabase)
                .watchByProject(project.id)
                .first)
            .map((item) => item.id),
        ['persisted-transaction'],
      );
      expect(
        (await DriftJournalRepository(fileDatabase)
                .watchByProject(project.id)
                .first)
            .map((item) => item.id),
        ['persisted-journal'],
      );
    } finally {
      await fileDatabase.close();
      await directory.delete(recursive: true);
    }
  });

  test('workshops and project memory persist and stay isolated by project', () async {
    final workshops = DriftWorkshopRepository(database);
    final memory = DriftProjectMemoryRepository(database);
    final now = DateTime.utc(2026, 12, 23);
    final session = WorkshopSession(
      id: 'workshop-a',
      projectId: 'project-a',
      kind: WorkshopKind.fiveWhys,
      title: 'Retards de livraison',
      summary: 'Manque de stock',
      content: const {'problem': 'Retards', 'why1': 'Stock insuffisant'},
      createdAt: now,
    );
    final decision = ProjectMemoryEntry(
      id: 'memory-a',
      projectId: 'project-a',
      kind: ProjectMemoryKind.decision,
      title: 'Tester un stock minimum',
      content: 'Maintenir une réserve pour les produits prioritaires.',
      tags: const ['opérations'],
      createdAt: now,
      updatedAt: now,
    );
    await workshops.save(session);
    await memory.save(decision);
    await workshops.save(WorkshopSession(
      id: 'workshop-b', projectId: 'project-b',
      kind: WorkshopKind.designThinking, title: 'Atelier B',
      summary: '', content: const {}, createdAt: now,
    ));
    await memory.save(ProjectMemoryEntry(
      id: 'memory-b', projectId: 'project-b',
      kind: ProjectMemoryKind.learning, title: 'Apprentissage B',
      content: 'Connaissance du projet B', createdAt: now, updatedAt: now,
    ));

    expect(await workshops.get(session.id), session);
    expect(await memory.get(decision.id), decision);
    expect((await workshops.watchByProject('project-a').first).map((v) => v.id), ['workshop-a']);
    expect((await memory.watchByProject('project-a').first).map((v) => v.id), ['memory-a']);

    await workshops.delete(session.id);
    await memory.delete(decision.id);
    expect(await workshops.get(session.id), isNull);
    expect(await memory.get(decision.id), isNull);
  });

  test('document versions, metadata, archive and deletion persist', () async {
    final repository = DriftDocumentRepository(database);
    final now = DateTime.utc(2026, 12, 23);
    final document = Document(
      id: 'doc-lifecycle', projectId: 'project-a', name: 'Dossier',
      kind: 'livrable', description: 'Dossier de candidature',
      tags: const ['jury', 'administratif'], linkedTaskId: 'task-a',
      updatedAt: now,
      versions: [DocumentVersion(
        id: 'v1', createdAt: now, label: 'v1',
        fileName: 'dossier.pdf', mimeType: 'application/pdf',
        sizeBytes: 4096, checksum: 'sha256:test', notes: 'Initial',
      )],
      recipients: const [], createdBy: 'test',
    );
    await repository.save(document);
    expect(await repository.get(document.id), document);

    final archived = Document(
      id: document.id, projectId: document.projectId, name: document.name,
      kind: document.kind, description: document.description, tags: document.tags,
      linkedTaskId: document.linkedTaskId, updatedAt: now, archivedAt: now,
      versions: document.versions, recipients: document.recipients,
      createdBy: document.createdBy,
    );
    await repository.save(archived);
    expect((await repository.get(document.id))?.isArchived, isTrue);

    await repository.delete(document.id);
    expect(await repository.get(document.id), isNull);
    expect((await database.pendingRecords()).any((row) =>
      row.entityType == 'document' && row.id == document.id && row.deletedAt != null), isTrue);
  });

  test('retry metadata survives restart and applies exponential backoff', () async {
    final now = DateTime.utc(2026, 12, 23, 10);
    await database.putRecord(type: 'project', id: 'retry-project', payload: '{"id":"retry-project"}');
    final firstRetry = await database.recordSyncFailure('project', 'retry-project', 'timeout', now: now);
    expect(firstRetry, now.add(const Duration(seconds: 2)));
    expect(await database.eligiblePendingRecords(now: now), isEmpty);
    expect(await database.eligiblePendingRecords(now: firstRetry), hasLength(1));

    final secondRetry = await database.recordSyncFailure('project', 'retry-project', 'still offline', now: firstRetry);
    expect(secondRetry, firstRetry.add(const Duration(seconds: 4)));
    expect((await database.syncAttemptMetadata('project', 'retry-project'))['attempts'], 2);

    await database.markRecordSynced('project', 'retry-project');
    expect(await database.pendingSyncCount(), 0);
    expect(await database.syncAttemptMetadata('project', 'retry-project'), isEmpty);
  });

  test('acknowledging a deleted record removes its tombstone', () async {
    await database.putRecord(type: 'contact', id: 'deleted-contact', payload: '{"id":"deleted-contact"}');
    await database.removeRecord('contact', 'deleted-contact');
    await database.markRecordSynced('contact', 'deleted-contact');
    expect(await database.record('contact', 'deleted-contact'), isNull);
    expect((await database.pendingRecords()).any((row) => row.id == 'deleted-contact'), isFalse);
  });

  test('SQLite integrity check succeeds on a healthy database', () async {
    await expectLater(database.validateIntegrity(), completes);
  });

  test('local writes are queued for future synchronization', () async {
    final project = Project(
      id: 'project-queue',
      name: 'Offline',
      problem: 'Offline first',
      targetAudience: 'Équipe',
      currentStageId: 'stage',
      createdAt: DateTime.utc(2026, 12, 20),
    );
    await DriftProjectRepository(database).save(project);

    expect(await database.pendingSyncCount(), 1);
    expect((await database.pendingRecords()).single.entityType, 'project');
  });
}
