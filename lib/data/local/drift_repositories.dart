import 'dart:async';

import 'package:drift/drift.dart';

import '../../core/windows/ui_state.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../services/sync_service.dart';
import '../repositories/repository_interfaces.dart';
import '../repositories/ui_state_repository.dart';
import 'entity_codec.dart';
import 'local_database.dart';

/// Single implementation shared by all repository providers. Every write is
/// committed to SQLite before its Future completes; watches are SQL-backed.
class DriftRepositories implements
    ProjectRepository,
    MemberRepository,
    StageRepository,
    NeedRepository,
    TaskRepository,
    CommitmentRepository,
    ProofRepository,
    JournalRepository,
    InitiativeRepository,
    ContactRepository,
    DocumentRepository,
    BmcRepository,
    PitchRepository,
    DossierRepository,
    TransactionRepository,
    UiStateRepository {
  DriftRepositories(this.db);

  final LocalDatabase db;

  T _decode<T>(LocalRecord row) =>
      decodeEntity(row.entityType, row.payload) as T;

  Stream<List<T>> _watch<T>(String type, {String? parentId}) =>
      db.watchRecords(type, parentId: parentId)
          .map((rows) => rows.map(_decode<T>).toList());

  Future<List<T>> _list<T>(String type, {String? parentId}) async =>
      (await db.records(type, parentId: parentId)).map(_decode<T>).toList();

  Future<T?> _get<T>(String type, String id) async {
    final row = await db.record(type, id);
    return row == null ? null : _decode<T>(row);
  }

  Future<void> _save(String type, String id, Object value, {String? parentId}) =>
      db.putRecord(type: type, id: id, parentId: parentId,
          payload: encodePayload(value));

  Future<void> _delete(String type, String id) => db.removeRecord(type, id);

  @override
  Stream<Project?> watchCurrent() => _watch<Project>('project', parentId: 'current')
      .map((items) => items.isEmpty ? null : items.first);

  @override
  Future<Project?> getCurrent() async {
    final items = await _list<Project>('project', parentId: 'current');
    return items.isEmpty ? null : items.first;
  }

  @override
  Future<void> save(Project project) =>
      _save('project', project.id, project, parentId: 'current');

  @override
  Stream<List<Member>> watchByProject(String projectId) =>
      _watch<Member>('member', parentId: projectId);

  @override
  Future<List<Member>> listByProject(String projectId) =>
      _list<Member>('member', parentId: projectId);

  @override
  Future<Member?> get(String id) => _get<Member>('member', id);

  @override
  Future<void> save(Member member) =>
      _save('member', member.id, member, parentId: member.projectId);

  @override
  Future<void> delete(String id) => _delete('member', id);

  @override
  Stream<List<Stage>> watchByProject(String projectId) =>
      _watch<Stage>('stage', parentId: projectId).map((items) {
        items.sort((a, b) => a.order.compareTo(b.order));
        return items;
      });

  @override
  Future<List<Stage>> listByProject(String projectId) async {
    final items = await _list<Stage>('stage', parentId: projectId);
    items.sort((a, b) => a.order.compareTo(b.order));
    return items;
  }

  @override
  Future<Stage?> get(String id) => _get<Stage>('stage', id);

  @override
  Future<void> save(Stage stage) =>
      _save('stage', stage.id, stage, parentId: stage.projectId);

  @override
  Future<void> saveAll(List<Stage> stages) async {
    await db.transaction(() async {
      for (final stage in stages) {
        await _save('stage', stage.id, stage, parentId: stage.projectId);
      }
    });
  }

  @override
  Future<void> delete(String id) => _delete('stage', id);

  @override
  Stream<List<Need>> watchByParent(NeedParentType type, String parentId) =>
      _watch<Need>('need', parentId: parentId)
          .map((items) => items.where((n) => n.parentType == type).toList());

  @override
  Future<List<Need>> listByParent(NeedParentType type, String parentId) async =>
      (await _list<Need>('need', parentId: parentId))
          .where((n) => n.parentType == type).toList();

  @override
  Future<void> save(Need need) =>
      _save('need', need.id, need, parentId: need.parentId);

  @override
  Future<void> delete(String id) => _delete('need', id);

  @override
  Stream<List<Task>> watchByStage(String stageId) =>
      _watch<Task>('task', parentId: stageId);

  @override
  Stream<List<Task>> watchByAssignee(String memberId) =>
      _watch<Task>('task').map((items) =>
          items.where((task) => task.assigneeId == memberId).toList());

  @override
  Future<List<Task>> listByStage(String stageId) =>
      _list<Task>('task', parentId: stageId);

  @override
  Future<List<Task>> listAll() => _list<Task>('task');

  @override
  Future<Task?> get(String id) => _get<Task>('task', id);

  @override
  Future<void> save(Task task) =>
      _save('task', task.id, task, parentId: task.stageId);

  @override
  Future<void> delete(String id) => _delete('task', id);

  String _weekKey(DateTime date) =>
      date.toIso8601String().substring(0, 10);

  @override
  Stream<Commitment?> watchForMemberWeek(String memberId, DateTime weekStart) =>
      _watch<Commitment>('commitment', parentId: memberId).map((items) {
        for (final item in items) {
          if (_weekKey(item.weekStart) == _weekKey(weekStart)) return item;
        }
        return null;
      });

  @override
  Future<Commitment?> getForMemberWeek(String memberId, DateTime weekStart) async {
    final items = await _list<Commitment>('commitment', parentId: memberId);
    for (final item in items) {
      if (_weekKey(item.weekStart) == _weekKey(weekStart)) return item;
    }
    return null;
  }

  @override
  Future<void> save(Commitment commitment) =>
      _save('commitment', commitment.id, commitment, parentId: commitment.memberId);

  @override
  Stream<List<Proof>> watchByTask(String taskId) =>
      _watch<Proof>('proof', parentId: taskId);

  @override
  Future<void> save(Proof proof) =>
      _save('proof', proof.id, proof, parentId: proof.taskId);

  @override
  Stream<List<JournalEntry>> watchAll({int limit = 50, int offset = 0}) =>
      _watch<JournalEntry>('journal').map((items) {
        items.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
        return items.skip(offset).take(limit).toList();
      });

  @override
  Future<void> add(JournalEntry entry) =>
      _save('journal', entry.id, entry);

  @override
  Stream<List<Initiative>> watchByStage(String stageId) =>
      _watch<Initiative>('initiative', parentId: stageId);

  @override
  Future<Initiative?> get(String id) => _get<Initiative>('initiative', id);

  @override
  Future<void> save(Initiative initiative) =>
      _save('initiative', initiative.id, initiative, parentId: initiative.stageId);

  @override
  Stream<List<Contact>> watchAll() => _watch<Contact>('contact');

  @override
  Future<Contact?> get(String id) => _get<Contact>('contact', id);

  @override
  Future<void> save(Contact contact) => _save('contact', contact.id, contact);

  @override
  Future<void> delete(String id) => _delete('contact', id);

  @override
  Stream<List<Document>> watchAll() => _watch<Document>('document');

  @override
  Future<void> save(Document document) =>
      _save('document', document.id, document, parentId: document.stageId);

  @override
  Stream<List<BmcVersion>> watchByProject(String projectId) =>
      _watch<BmcVersion>('bmc', parentId: projectId).map((items) {
        items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return items;
      });

  @override
  Future<void> save(BmcVersion version) =>
      _save('bmc', version.id, version, parentId: version.projectId);

  @override
  Stream<List<Pitch>> watchAll() => _watch<Pitch>('pitch');

  @override
  Future<Pitch?> get(String id) => _get<Pitch>('pitch', id);

  @override
  Future<void> save(Pitch pitch) => _save('pitch', pitch.id, pitch);

  @override
  Future<void> delete(String id) => _delete('pitch', id);

  @override
  Stream<List<Dossier>> watchAll() => _watch<Dossier>('dossier');

  @override
  Future<Dossier?> get(String id) => _get<Dossier>('dossier', id);

  @override
  Future<void> save(Dossier dossier) => _save('dossier', dossier.id, dossier);

  @override
  Future<void> delete(String id) => _delete('dossier', id);

  @override
  Stream<List<Transaction>> watchAll() =>
      _watch<Transaction>('transaction').map((items) {
        items.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
        return items;
      });

  @override
  Future<void> save(Transaction tx) =>
      _save('transaction', tx.id, tx);

  @override
  Future<void> delete(String id) => _delete('transaction', id);

  @override
  Stream<UiState> watch() =>
      _watch<UiState>('ui_state', parentId: 'main').map(
        (items) => items.isEmpty ? const UiState() : items.first);

  @override
  Future<UiState> get() async {
    final items = await _list<UiState>('ui_state', parentId: 'main');
    return items.isEmpty ? const UiState() : items.first;
  }

  @override
  Future<void> save(UiState state) =>
      _save('ui_state', 'main', state, parentId: 'main');
}

/// Sync is intentionally offline-only until a real remote endpoint and account
/// strategy are configured. Local writes are queued in SQLite's pending state.
class LocalSyncService implements SyncService {
  LocalSyncService(this.db) {
    refresh();
  }

  final LocalDatabase db;
  final _controller = StreamController<SyncState>.broadcast();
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

  void dispose() => _controller.close();
}
