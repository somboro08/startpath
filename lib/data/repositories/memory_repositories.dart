import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import 'repository_interfaces.dart';

class MemoryStore {
  Project? project;
  final projects = <String, Project>{};
  final members = <String, Member>{};
  final stages = <String, Stage>{};
  final needs = <String, Need>{};
  final tasks = <String, Task>{};
  final commitments = <String, Commitment>{};
  final proofs = <String, Proof>{};
  final journal = <JournalEntry>[];
  final initiatives = <String, Initiative>{};
  final contacts = <String, Contact>{};
  final documents = <String, Document>{};
  final bmcVersions = <String, BmcVersion>{};
  final pitches = <String, Pitch>{};
  final dossiers = <String, Dossier>{};
  final transactions = <String, Transaction>{};
  final workshops = <String, WorkshopSession>{};
  final projectMemory = <String, ProjectMemoryEntry>{};

  final _changes = StreamController<DataChangedEvent>.broadcast();
  Stream<DataChangedEvent> get changes => _changes.stream;

  void notify(String type, String id) {
    if (!_changes.isClosed) {
      _changes.add(DataChangedEvent(type, id));
    }
  }

  void clear() {
    project = null;
    projects.clear();
    members.clear();
    stages.clear();
    needs.clear();
    tasks.clear();
    commitments.clear();
    proofs.clear();
    journal.clear();
    initiatives.clear();
    contacts.clear();
    documents.clear();
    bmcVersions.clear();
    pitches.clear();
    dossiers.clear();
    transactions.clear();
    workshops.clear();
    projectMemory.clear();
  }

  void dispose() {
    _changes.close();
  }
}

final memoryStoreProvider = Provider<MemoryStore>((ref) {
  final store = MemoryStore();
  ref.onDispose(store.dispose);
  return store;
});

class MemoryProjectRepository implements ProjectRepository {
  MemoryProjectRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Project>> watchAll() async* {
    yield _store.projects.values.toList();
    await for (final e in _store.changes) {
      if (e.entityType == 'project') yield _store.projects.values.toList();
    }
  }

  @override
  Future<List<Project>> listAll() async => _store.projects.values.toList();

  @override
  Stream<Project?> watchCurrent() async* {
    yield _store.project;
    await for (final e in _store.changes) {
      if (e.entityType == 'project') yield _store.project;
    }
  }

  @override
  Future<Project?> getCurrent() async => _store.project;

  @override
  Future<void> save(Project project, {bool makeCurrent = true}) async {
    _store.projects[project.id] = project;
    if (makeCurrent) _store.project = project;
    _store.notify('project', project.id);
  }

  @override
  Future<void> setCurrent(String projectId) async {
    final p = _store.projects[projectId];
    if (p != null) {
      _store.project = p;
      _store.notify('project', projectId);
    }
  }
}

class MemoryMemberRepository implements MemberRepository {
  MemoryMemberRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Member>> watchByProject(String projectId) async* {
    yield _list(projectId);
    await for (final e in _store.changes) {
      if (e.entityType == 'member') yield _list(projectId);
    }
  }

  List<Member> _list(String projectId) => _store.members.values
      .where((m) => m.projectId == projectId)
      .toList();

  @override
  Future<List<Member>> listByProject(String projectId) async => _list(projectId);

  @override
  Future<Member?> get(String id) async => _store.members[id];

  @override
  Future<void> save(Member member) async {
    _store.members[member.id] = member;
    _store.notify('member', member.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.members.remove(id);
    _store.notify('member', id);
  }
}

class MemoryStageRepository implements StageRepository {
  MemoryStageRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Stage>> watchByProject(String projectId) async* {
    yield _list(projectId);
    await for (final e in _store.changes) {
      if (e.entityType == 'stage') yield _list(projectId);
    }
  }

  List<Stage> _list(String projectId) {
    final list = _store.stages.values
        .where((s) => s.projectId == projectId)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  @override
  Future<List<Stage>> listByProject(String projectId) async => _list(projectId);

  @override
  Future<Stage?> get(String id) async => _store.stages[id];

  @override
  Future<void> save(Stage stage) async {
    _store.stages[stage.id] = stage;
    _store.notify('stage', stage.id);
  }

  @override
  Future<void> saveAll(List<Stage> stages) async {
    for (final s in stages) {
      _store.stages[s.id] = s;
    }
    if (stages.isNotEmpty) _store.notify('stage', stages.first.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.stages.remove(id);
    _store.notify('stage', id);
  }
}

class MemoryNeedRepository implements NeedRepository {
  MemoryNeedRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Need>> watchByParent(NeedParentType type, String parentId) async* {
    yield _list(type, parentId);
    await for (final e in _store.changes) {
      if (e.entityType == 'need') yield _list(type, parentId);
    }
  }

  List<Need> _list(NeedParentType type, String parentId) => _store.needs.values
      .where((n) => n.parentType == type && n.parentId == parentId)
      .toList();

  @override
  Future<List<Need>> listByParent(NeedParentType type, String parentId) async =>
      _list(type, parentId);

  @override
  Future<void> save(Need need) async {
    _store.needs[need.id] = need;
    _store.notify('need', need.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.needs.remove(id);
    _store.notify('need', id);
  }
}

class MemoryTaskRepository implements TaskRepository {
  MemoryTaskRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Task>> watchByStage(String stageId) async* {
    yield _byStage(stageId);
    await for (final e in _store.changes) {
      if (e.entityType == 'task') yield _byStage(stageId);
    }
  }

  @override
  Stream<List<Task>> watchByAssignee(String memberId) async* {
    yield _byAssignee(memberId);
    await for (final e in _store.changes) {
      if (e.entityType == 'task') yield _byAssignee(memberId);
    }
  }

  List<Task> _byStage(String stageId) =>
      _store.tasks.values.where((t) => t.stageId == stageId).toList();

  List<Task> _byAssignee(String memberId) =>
      _store.tasks.values.where((t) => t.assigneeId == memberId).toList();

  @override
  Stream<List<Task>> watchAll() async* {
    yield _store.tasks.values.toList();
    await for (final event in _store.changes) {
      if (event.entityType == 'task') yield _store.tasks.values.toList();
    }
  }

  @override
  Future<List<Task>> listByStage(String stageId) async => _byStage(stageId);

  @override
  Future<List<Task>> listAll() async => _store.tasks.values.toList();

  @override
  Future<Task?> get(String id) async => _store.tasks[id];

  @override
  Future<void> save(Task task) async {
    _store.tasks[task.id] = task;
    _store.notify('task', task.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.tasks.remove(id);
    _store.notify('task', id);
  }
}

class MemoryCommitmentRepository implements CommitmentRepository {
  MemoryCommitmentRepository(this._store);
  final MemoryStore _store;

  String _key(String memberId, DateTime weekStart) =>
      '$memberId|${weekStart.toIso8601String().substring(0, 10)}';

  @override
  Stream<Commitment?> watchForMemberWeek(
      String memberId, DateTime weekStart) async* {
    yield _store.commitments[_key(memberId, weekStart)];
    await for (final e in _store.changes) {
      if (e.entityType == 'commitment') {
        yield _store.commitments[_key(memberId, weekStart)];
      }
    }
  }

  @override
  Future<Commitment?> getForMemberWeek(
          String memberId, DateTime weekStart) async =>
      _store.commitments[_key(memberId, weekStart)];

  @override
  Future<void> save(Commitment commitment) async {
    final k = _key(commitment.memberId, commitment.weekStart);
    _store.commitments[k] = commitment;
    _store.notify('commitment', commitment.id);
  }
}

class MemoryProofRepository implements ProofRepository {
  MemoryProofRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Proof>> watchByTask(String taskId) async* {
    yield _list(taskId);
    await for (final e in _store.changes) {
      if (e.entityType == 'proof') yield _list(taskId);
    }
  }

  List<Proof> _list(String taskId) =>
      _store.proofs.values.where((p) => p.taskId == taskId).toList();

  @override
  Future<void> save(Proof proof) async {
    _store.proofs[proof.id] = proof;
    _store.notify('proof', proof.id);
  }
}

class MemoryJournalRepository implements JournalRepository {
  MemoryJournalRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<JournalEntry>> watchByProject(String projectId, {int limit = 50, int offset = 0}) async* {
    yield _page(limit, offset, projectId: projectId);
    await for (final e in _store.changes) {
      if (e.entityType == 'journal') yield _page(limit, offset, projectId: projectId);
    }
  }

  @override
  Stream<List<JournalEntry>> watchAll({int limit = 50, int offset = 0}) async* {
    yield _page(limit, offset);
    await for (final e in _store.changes) {
      if (e.entityType == 'journal') yield _page(limit, offset);
    }
  }

  List<JournalEntry> _page(int limit, int offset, {String? projectId}) {
    final sorted = _store.journal.where((entry) => projectId == null || entry.projectId == projectId).toList()
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return sorted.skip(offset).take(limit).toList();
  }

  @override
  Future<void> add(JournalEntry entry) async {
    _store.journal.add(entry);
    _store.notify('journal', entry.id);
  }
}

class MemoryInitiativeRepository implements InitiativeRepository {
  MemoryInitiativeRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Initiative>> watchAll() async* {
    yield _store.initiatives.values.toList();
    await for (final event in _store.changes) {
      if (event.entityType == 'initiative') {
        yield _store.initiatives.values.toList();
      }
    }
  }

  @override
  Stream<List<Initiative>> watchByStage(String stageId) async* {
    yield _list(stageId);
    await for (final e in _store.changes) {
      if (e.entityType == 'initiative') yield _list(stageId);
    }
  }

  List<Initiative> _list(String stageId) =>
      _store.initiatives.values.where((i) => i.stageId == stageId).toList();

  @override
  Future<Initiative?> get(String id) async => _store.initiatives[id];

  @override
  Future<void> save(Initiative initiative) async {
    _store.initiatives[initiative.id] = initiative;
    _store.notify('initiative', initiative.id);
  }
}

class MemoryContactRepository implements ContactRepository {
  MemoryContactRepository(this._store);
  final MemoryStore _store;

  List<Contact> _list(String id) =>
      _store.contacts.values.where((value) => value.projectId == id).toList();

  @override
  Stream<List<Contact>> watchByProject(String id) async* {
    yield _list(id);
    yield* _store.changes.where((e) => e.entityType == 'contact').map((_) => _list(id));
  }

  @override
  Stream<List<Contact>> watchAll() async* {
    yield _store.contacts.values.toList();
    yield* _store.changes.where((e) => e.entityType == 'contact').map((_) => _store.contacts.values.toList());
  }

  @override
  Future<Contact?> get(String id) async => _store.contacts[id];

  @override
  Future<void> save(Contact value) async {
    _store.contacts[value.id] = value;
    _store.notify('contact', value.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.contacts.remove(id);
    _store.notify('contact', id);
  }
}

class MemoryDocumentRepository implements DocumentRepository {
  MemoryDocumentRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Document>> watchByProject(String id) async* {
    List<Document> list() => _store.documents.values.where((value) => value.projectId == id).toList();
    yield list();
    yield* _store.changes.where((e) => e.entityType == 'document').map((_) => list());
  }

  @override
  Stream<List<Document>> watchAll() async* {
    yield _store.documents.values.toList();
    yield* _store.changes.where((e) => e.entityType == 'document').map((_) => _store.documents.values.toList());
  }

  @override
  Future<Document?> get(String id) async => _store.documents[id];

  @override
  Future<void> save(Document value) async {
    _store.documents[value.id] = value;
    _store.notify('document', value.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.documents.remove(id);
    _store.notify('document', id);
  }
}

class MemoryBmcRepository implements BmcRepository {
  MemoryBmcRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<BmcVersion>> watchByProject(String projectId) async* {
    yield _list(projectId);
    await for (final e in _store.changes) {
      if (e.entityType == 'bmc') yield _list(projectId);
    }
  }

  List<BmcVersion> _list(String projectId) => _store.bmcVersions.values
      .where((v) => v.projectId == projectId)
      .toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<void> save(BmcVersion version) async {
    _store.bmcVersions[version.id] = version;
    _store.notify('bmc', version.id);
  }
}

class MemoryPitchRepository implements PitchRepository {
  MemoryPitchRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Pitch>> watchByProject(String id) async* {
    List<Pitch> list() => _store.pitches.values.where((value) => value.projectId == id).toList();
    yield list();
    yield* _store.changes.where((e) => e.entityType == 'pitch').map((_) => list());
  }

  @override
  Stream<List<Pitch>> watchAll() async* {
    yield _store.pitches.values.toList();
    yield* _store.changes.where((e) => e.entityType == 'pitch').map((_) => _store.pitches.values.toList());
  }

  @override
  Future<Pitch?> get(String id) async => _store.pitches[id];

  @override
  Future<void> save(Pitch value) async {
    _store.pitches[value.id] = value;
    _store.notify('pitch', value.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.pitches.remove(id);
    _store.notify('pitch', id);
  }
}

class MemoryDossierRepository implements DossierRepository {
  MemoryDossierRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Dossier>> watchByProject(String id) async* {
    List<Dossier> list() => _store.dossiers.values.where((value) => value.projectId == id).toList();
    yield list();
    yield* _store.changes.where((e) => e.entityType == 'dossier').map((_) => list());
  }

  @override
  Stream<List<Dossier>> watchAll() async* {
    yield _store.dossiers.values.toList();
    yield* _store.changes.where((e) => e.entityType == 'dossier').map((_) => _store.dossiers.values.toList());
  }

  @override
  Future<Dossier?> get(String id) async => _store.dossiers[id];

  @override
  Future<void> save(Dossier value) async {
    _store.dossiers[value.id] = value;
    _store.notify('dossier', value.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.dossiers.remove(id);
    _store.notify('dossier', id);
  }
}

class MemoryTransactionRepository implements TransactionRepository {
  MemoryTransactionRepository(this._store);
  final MemoryStore _store;

  @override
  Stream<List<Transaction>> watchByProject(String projectId) async* {
    yield _sorted().where((tx) => tx.projectId == projectId).toList();
    yield* _store.changes
        .where((e) => e.entityType == 'transaction')
        .map((_) => _sorted()
            .where((tx) => tx.projectId == projectId)
            .toList());
  }

  @override
  Stream<List<Transaction>> watchAll() async* {
    yield _sorted();
    yield* _store.changes
        .where((e) => e.entityType == 'transaction')
        .map((_) => _sorted());
  }

  List<Transaction> _sorted() {
    final list = _store.transactions.values.toList();
    list.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return list;
  }

  @override
  Future<void> save(Transaction tx) async {
    _store.transactions[tx.id] = tx;
    _store.notify('transaction', tx.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.transactions.remove(id);
    _store.notify('transaction', id);
  }
}

class MemoryWorkshopRepository implements WorkshopRepository {
  MemoryWorkshopRepository(this._store);
  final MemoryStore _store;

  List<WorkshopSession> _list(String projectId) =>
      _store.workshops.values.where((v) => v.projectId == projectId).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Stream<List<WorkshopSession>> watchByProject(String projectId) async* {
    yield _list(projectId);
    await for (final event in _store.changes) {
      if (event.entityType == 'workshop') yield _list(projectId);
    }
  }

  @override
  Future<WorkshopSession?> get(String id) async => _store.workshops[id];

  @override
  Future<void> save(WorkshopSession value) async {
    _store.workshops[value.id] = value;
    _store.notify('workshop', value.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.workshops.remove(id);
    _store.notify('workshop', id);
  }
}

class MemoryProjectMemoryRepository implements ProjectMemoryRepository {
  MemoryProjectMemoryRepository(this._store);
  final MemoryStore _store;

  List<ProjectMemoryEntry> _list(String projectId) =>
      _store.projectMemory.values.where((v) => v.projectId == projectId).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  @override
  Stream<List<ProjectMemoryEntry>> watchByProject(String projectId) async* {
    yield _list(projectId);
    await for (final event in _store.changes) {
      if (event.entityType == 'project_memory') yield _list(projectId);
    }
  }

  @override
  Future<ProjectMemoryEntry?> get(String id) async => _store.projectMemory[id];

  @override
  Future<void> save(ProjectMemoryEntry value) async {
    _store.projectMemory[value.id] = value;
    _store.notify('project_memory', value.id);
  }

  @override
  Future<void> delete(String id) async {
    _store.projectMemory.remove(id);
    _store.notify('project_memory', id);
  }
}
