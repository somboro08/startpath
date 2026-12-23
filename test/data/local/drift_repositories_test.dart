import 'dart:async';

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
