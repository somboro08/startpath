import 'dart:async';

import '../../core/windows/ui_state.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../services/sync_service.dart';
import '../repositories/repository_interfaces.dart';
import '../repositories/ui_state_repository.dart';
import 'entity_codec.dart';
import 'local_database.dart';

abstract class DriftRepositoryBase {
  DriftRepositoryBase(this.db);
  final LocalDatabase db;

  T decode<T>(LocalRecord row) =>
      decodeEntity(row.entityType, row.payload) as T;

  Stream<List<T>> watchRecordsOf<T>(String type, {String? parentId}) =>
      db.watchRecords(type, parentId: parentId)
          .map((rows) => rows.map(decode<T>).toList());

  Future<List<T>> list<T>(String type, {String? parentId}) async =>
      (await db.records(type, parentId: parentId)).map(decode<T>).toList();

  Future<T?> readRecord<T>(String type, String id) async {
    final row = await db.record(type, id);
    return row == null ? null : decode<T>(row);
  }

  Future<void> saveRecord(String type, String id, Object value,
          {String? parentId}) =>
      db.putRecord(
          type: type,
          id: id,
          parentId: parentId,
          payload: encodePayload(value));

  Future<void> deleteRecord(String type, String id) =>
      db.removeRecord(type, id);

  String weekKey(DateTime date) => date.toIso8601String().substring(0, 10);
}

class DriftProjectRepository extends DriftRepositoryBase
    implements ProjectRepository {
  DriftProjectRepository(super.db);

  List<Project> _unique(List<Project> items) {
    final map = <String, Project>{};
    for (final p in items) {
      map[p.id] = p;
    }
    final list = map.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  @override
  Stream<List<Project>> watchAll() =>
      watchRecordsOf<Project>('project').map(_unique);

  @override
  Future<List<Project>> listAll() async =>
      _unique(await list<Project>('project'));

  @override
  Stream<Project?> watchCurrent() =>
      watchRecordsOf<Project>('project', parentId: 'current')
          .map((items) => items.isEmpty ? null : items.first);

  @override
  Future<Project?> getCurrent() async {
    final items = await list<Project>('project', parentId: 'current');
    if (items.isNotEmpty) return items.first;
    // Fallback: first project in catalog
    final all = await listAll();
    return all.isEmpty ? null : all.first;
  }

  @override
  Future<void> save(Project project, {bool makeCurrent = true}) async {
    await db.transaction(() async {
      if (makeCurrent) {
        final currents =
            await db.records('project', parentId: 'current');
        for (final row in currents) {
          if (row.id == project.id) continue;
          final other = decodeEntity(row.entityType, row.payload) as Project;
          await saveRecord('project', other.id, other, parentId: 'all');
        }
        await saveRecord('project', project.id, project, parentId: 'current');
      } else {
        await saveRecord('project', project.id, project, parentId: 'all');
      }
    });
  }

  @override
  Future<void> setCurrent(String projectId) async {
    final project = await readRecord<Project>('project', projectId);
    if (project == null) {
      throw StateError('Projet introuvable: $projectId');
    }
    await save(project, makeCurrent: true);
  }
}

class DriftMemberRepository extends DriftRepositoryBase
    implements MemberRepository {
  DriftMemberRepository(super.db);
  @override
  Stream<List<Member>> watchByProject(String id) =>
      watchRecordsOf<Member>('member', parentId: id);
  @override
  Future<List<Member>> listByProject(String id) =>
      list<Member>('member', parentId: id);
  @override
  Future<Member?> get(String id) => super.readRecord<Member>('member', id);
  @override
  Future<void> save(Member value) =>
      saveRecord('member', value.id, value, parentId: value.projectId);
  @override
  Future<void> delete(String id) => deleteRecord('member', id);
}

class DriftStageRepository extends DriftRepositoryBase
    implements StageRepository {
  DriftStageRepository(super.db);
  @override
  Stream<List<Stage>> watchByProject(String id) =>
      watchRecordsOf<Stage>('stage', parentId: id)
          .map((items) => items..sort((a, b) => a.order.compareTo(b.order)));
  @override
  Future<List<Stage>> listByProject(String id) async {
    final items = await list<Stage>('stage', parentId: id);
    items.sort((a, b) => a.order.compareTo(b.order));
    return items;
  }
  @override
  Future<Stage?> get(String id) => super.readRecord<Stage>('stage', id);
  @override
  Future<void> save(Stage value) =>
      saveRecord('stage', value.id, value, parentId: value.projectId);
  @override
  Future<void> saveAll(List<Stage> values) async {
    await db.transaction(() async {
      for (final value in values) {
        await saveRecord('stage', value.id, value, parentId: value.projectId);
      }
    });
  }
  @override
  Future<void> delete(String id) => deleteRecord('stage', id);
}

class DriftNeedRepository extends DriftRepositoryBase implements NeedRepository {
  DriftNeedRepository(super.db);
  @override
  Stream<List<Need>> watchByParent(NeedParentType type, String id) =>
      watchRecordsOf<Need>('need', parentId: id).map(
          (items) => items.where((item) => item.parentType == type).toList());
  @override
  Future<List<Need>> listByParent(NeedParentType type, String id) async =>
      (await list<Need>('need', parentId: id))
          .where((item) => item.parentType == type)
          .toList();
  @override
  Future<void> save(Need value) =>
      saveRecord('need', value.id, value, parentId: value.parentId);
  @override
  Future<void> delete(String id) => deleteRecord('need', id);
}

class DriftTaskRepository extends DriftRepositoryBase implements TaskRepository {
  DriftTaskRepository(super.db);
  @override
  Stream<List<Task>> watchByStage(String id) =>
      watchRecordsOf<Task>('task', parentId: id);
  @override
  Stream<List<Task>> watchByAssignee(String id) => watchRecordsOf<Task>('task')
      .map((items) => items.where((item) => item.assigneeId == id).toList());
  @override
  Stream<List<Task>> watchAll() => watchRecordsOf<Task>('task');
  @override
  Future<List<Task>> listByStage(String id) => list<Task>('task', parentId: id);
  @override
  Future<List<Task>> listAll() => list<Task>('task');
  @override
  Future<Task?> get(String id) => super.readRecord<Task>('task', id);
  @override
  Future<void> save(Task value) =>
      saveRecord('task', value.id, value, parentId: value.stageId);
  @override
  Future<void> delete(String id) => deleteRecord('task', id);
}

class DriftCommitmentRepository extends DriftRepositoryBase
    implements CommitmentRepository {
  DriftCommitmentRepository(super.db);
  @override
  Stream<Commitment?> watchForMemberWeek(String memberId, DateTime weekStart) =>
      watchRecordsOf<Commitment>('commitment', parentId: memberId).map((items) {
        for (final item in items) {
          if (weekKey(item.weekStart) == weekKey(weekStart)) return item;
        }
        return null;
      });
  @override
  Future<Commitment?> getForMemberWeek(
      String memberId, DateTime weekStart) async {
    final items = await list<Commitment>('commitment', parentId: memberId);
    for (final item in items) {
      if (weekKey(item.weekStart) == weekKey(weekStart)) return item;
    }
    return null;
  }
  @override
  Future<void> save(Commitment value) =>
      saveRecord('commitment', value.id, value, parentId: value.memberId);
}

class DriftProofRepository extends DriftRepositoryBase
    implements ProofRepository {
  DriftProofRepository(super.db);
  @override
  Stream<List<Proof>> watchByTask(String id) =>
      watchRecordsOf<Proof>('proof', parentId: id);
  @override
  Future<void> save(Proof value) =>
      saveRecord('proof', value.id, value, parentId: value.taskId);
}

class DriftJournalRepository extends DriftRepositoryBase
    implements JournalRepository {
  DriftJournalRepository(super.db);
  @override
  Stream<List<JournalEntry>> watchByProject(String projectId, {int limit = 50, int offset = 0}) =>
      _watchJournal(parentId: projectId, limit: limit, offset: offset);

  @override
  Stream<List<JournalEntry>> watchAll({int limit = 50, int offset = 0}) =>
      _watchJournal(limit: limit, offset: offset);

  Stream<List<JournalEntry>> _watchJournal({String? parentId, required int limit, required int offset}) =>
      watchRecordsOf<JournalEntry>('journal', parentId: parentId).map((items) {
        items.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
        return items.skip(offset).take(limit).toList();
      });

  @override
  Future<void> add(JournalEntry value) => saveRecord('journal', value.id, value, parentId: value.projectId);
}

class DriftInitiativeRepository extends DriftRepositoryBase
    implements InitiativeRepository {
  DriftInitiativeRepository(super.db);
  @override
  Stream<List<Initiative>> watchAll() =>
      watchRecordsOf<Initiative>('initiative');
  @override
  Stream<List<Initiative>> watchByStage(String id) =>
      watchRecordsOf<Initiative>('initiative', parentId: id);
  @override
  Future<Initiative?> get(String id) =>
      super.readRecord<Initiative>('initiative', id);
  @override
  Future<void> save(Initiative value) =>
      saveRecord('initiative', value.id, value, parentId: value.stageId);
}

class DriftContactRepository extends DriftRepositoryBase
    implements ContactRepository {
  DriftContactRepository(super.db);
  @override
  Stream<List<Contact>> watchByProject(String id) =>
      watchRecordsOf<Contact>('contact', parentId: id);
  @override
  Stream<List<Contact>> watchAll() => watchRecordsOf<Contact>('contact');
  @override
  Future<Contact?> get(String id) => super.readRecord<Contact>('contact', id);
  @override
  Future<void> save(Contact value) =>
      saveRecord('contact', value.id, value, parentId: value.projectId);
  @override
  Future<void> delete(String id) => deleteRecord('contact', id);
}

class DriftDocumentRepository extends DriftRepositoryBase
    implements DocumentRepository {
  DriftDocumentRepository(super.db);
  @override
  Stream<List<Document>> watchByProject(String id) =>
      watchRecordsOf<Document>('document', parentId: id);
  @override
  Stream<List<Document>> watchAll() => watchRecordsOf<Document>('document');
  @override
  Future<Document?> get(String id) => super.readRecord<Document>('document', id);
  @override
  Future<void> save(Document value) =>
      saveRecord('document', value.id, value, parentId: value.projectId);
  @override
  Future<void> delete(String id) => deleteRecord('document', id);
}

class DriftBmcRepository extends DriftRepositoryBase implements BmcRepository {
  DriftBmcRepository(super.db);
  @override
  Stream<List<BmcVersion>> watchByProject(String id) =>
      watchRecordsOf<BmcVersion>('bmc', parentId: id).map((items) {
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return items;
      });
  @override
  Future<void> save(BmcVersion value) =>
      saveRecord('bmc', value.id, value, parentId: value.projectId);
}

class DriftPitchRepository extends DriftRepositoryBase implements PitchRepository {
  DriftPitchRepository(super.db);
  @override
  Stream<List<Pitch>> watchByProject(String id) =>
      watchRecordsOf<Pitch>('pitch', parentId: id);
  @override
  Stream<List<Pitch>> watchAll() => watchRecordsOf<Pitch>('pitch');
  @override
  Future<Pitch?> get(String id) => super.readRecord<Pitch>('pitch', id);
  @override
  Future<void> save(Pitch value) =>
      saveRecord('pitch', value.id, value, parentId: value.projectId);
  @override
  Future<void> delete(String id) => deleteRecord('pitch', id);
}

class DriftDossierRepository extends DriftRepositoryBase
    implements DossierRepository {
  DriftDossierRepository(super.db);
  @override
  Stream<List<Dossier>> watchByProject(String id) =>
      watchRecordsOf<Dossier>('dossier', parentId: id);
  @override
  Stream<List<Dossier>> watchAll() => watchRecordsOf<Dossier>('dossier');
  @override
  Future<Dossier?> get(String id) => super.readRecord<Dossier>('dossier', id);
  @override
  Future<void> save(Dossier value) =>
      saveRecord('dossier', value.id, value, parentId: value.projectId);
  @override
  Future<void> delete(String id) => deleteRecord('dossier', id);
}

class DriftTransactionRepository extends DriftRepositoryBase
    implements TransactionRepository {
  DriftTransactionRepository(super.db);

  List<Transaction> _sorted(List<Transaction> items) {
    items.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return items;
  }

  @override
  Stream<List<Transaction>> watchByProject(String projectId) =>
      watchRecordsOf<Transaction>('transaction', parentId: projectId)
          .map(_sorted);

  @override
  Stream<List<Transaction>> watchAll() =>
      watchRecordsOf<Transaction>('transaction').map(_sorted);

  @override
  Future<void> save(Transaction value) =>
      saveRecord('transaction', value.id, value,
          parentId: value.projectId);

  @override
  Future<void> delete(String id) => deleteRecord('transaction', id);
}

class DriftUiStateRepository extends DriftRepositoryBase
    implements UiStateRepository {
  DriftUiStateRepository(super.db);
  @override
  Stream<UiState> watch() =>
      watchRecordsOf<UiState>('ui_state', parentId: 'main')
          .map((items) => items.isEmpty ? const UiState() : items.first);
  @override
  Future<UiState> get() async {
    final items = await list<UiState>('ui_state', parentId: 'main');
    return items.isEmpty ? const UiState() : items.first;
  }
  @override
  Future<void> save(UiState value) =>
      saveRecord('ui_state', 'main', value, parentId: 'main');
}

class LocalSyncService implements SyncService {
  LocalSyncService(this.db) {
    refresh();
    _changes = db.select(db.localRecords).watch().listen((_) => refresh());
  }
  final LocalDatabase db;
  final _controller = StreamController<SyncState>.broadcast();
  late final StreamSubscription<List<LocalRecord>> _changes;
  SyncState _current = SyncState.offline;
  int pendingCount = 0;

  @override
  SyncState get current => _current;
  @override
  Stream<SyncState> get state => _controller.stream;

  Future<void> refresh() async {
    pendingCount = await db.pendingSyncCount();
    await setState(SyncState.offline);
  }

  @override
  Future<void> setState(SyncState state) async {
    _current = state;
    if (!_controller.isClosed) _controller.add(state);
  }

  @override
  Future<void> markPending(int count) async {
    pendingCount = count;
    await setState(SyncState.offline);
  }

  Future<void> dispose() async {
    await _changes.cancel();
    await _controller.close();
  }
}

class DriftWorkshopRepository extends DriftRepositoryBase
    implements WorkshopRepository {
  DriftWorkshopRepository(super.db);

  @override
  Stream<List<WorkshopSession>> watchByProject(String projectId) =>
      watchRecordsOf<WorkshopSession>('workshop', parentId: projectId)
        .map((items) => items..sort((a, b) => b.createdAt.compareTo(a.createdAt)));

  @override
  Future<WorkshopSession?> get(String id) =>
      super.readRecord<WorkshopSession>('workshop', id);

  @override
  Future<void> save(WorkshopSession value) =>
      saveRecord('workshop', value.id, value, parentId: value.projectId);

  @override
  Future<void> delete(String id) => deleteRecord('workshop', id);
}

class DriftProjectMemoryRepository extends DriftRepositoryBase
    implements ProjectMemoryRepository {
  DriftProjectMemoryRepository(super.db);

  @override
  Stream<List<ProjectMemoryEntry>> watchByProject(String projectId) =>
      watchRecordsOf<ProjectMemoryEntry>('project_memory', parentId: projectId)
        .map((items) => items..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)));

  @override
  Future<ProjectMemoryEntry?> get(String id) =>
      super.readRecord<ProjectMemoryEntry>('project_memory', id);

  @override
  Future<void> save(ProjectMemoryEntry value) =>
      saveRecord('project_memory', value.id, value, parentId: value.projectId);

  @override
  Future<void> delete(String id) => deleteRecord('project_memory', id);
}
