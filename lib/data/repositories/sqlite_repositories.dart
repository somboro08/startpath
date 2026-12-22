import 'dart:async';

import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../db/app_database.dart';
import 'repository_interfaces.dart';

/// Project repository backed by the local SQLite file.
class SqliteProjectRepository implements ProjectRepository {
  SqliteProjectRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<Project?> watchCurrent() async* {
    yield _db.getCurrentProject();
    await for (final e in _db.changes) {
      if (e.entityType == 'project') yield _db.getCurrentProject();
    }
  }

  @override
  Future<Project?> getCurrent() async => _db.getCurrentProject();

  @override
  Stream<List<Project>> watchAll() async* {
    yield _db.listProjects();
    await for (final e in _db.changes) {
      if (e.entityType == 'project') yield _db.listProjects();
    }
  }

  @override
  Future<List<Project>> listAll() async => _db.listProjects();

  @override
  Future<void> save(Project project, {bool makeCurrent = true}) async {
    _db.saveProject(project, makeCurrent: makeCurrent);
  }

  @override
  Future<void> setCurrent(String projectId) async {
    _db.setCurrentProject(projectId);
  }
}

class SqliteMemberRepository implements MemberRepository {
  SqliteMemberRepository(this._db);
  final AppDatabase _db;

  List<Member> _list(String projectId) => _db.listMembers(projectId);

  @override
  Stream<List<Member>> watchByProject(String projectId) async* {
    yield _list(projectId);
    await for (final e in _db.changes) {
      if (e.entityType == 'member') yield _list(projectId);
    }
  }

  @override
  Future<List<Member>> listByProject(String projectId) async =>
      _list(projectId);

  @override
  Future<Member?> get(String id) async {
    final current = _db.getCurrentProject();
    if (current == null) return null;
    for (final m in _list(current.id)) {
      if (m.id == id) return m;
    }
    return null;
  }

  @override
  Future<void> save(Member member) async => _db.saveMember(member);

  @override
  Future<void> delete(String id) async {
    try {
      (_db as dynamic).deleteMember(id);
    } catch (_) {}
  }
}

class SqliteStageRepository implements StageRepository {
  SqliteStageRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Stage>> watchByProject(String projectId) async* {
    yield _db.listStages(projectId);
    await for (final e in _db.changes) {
      if (e.entityType == 'stage') yield _db.listStages(projectId);
    }
  }

  @override
  Future<List<Stage>> listByProject(String projectId) async =>
      _db.listStages(projectId);

  @override
  Future<Stage?> get(String id) async {
    final current = _db.getCurrentProject();
    if (current == null) return null;
    for (final s in _db.listStages(current.id)) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<void> save(Stage stage) async => _db.saveStage(stage);

  @override
  Future<void> saveAll(List<Stage> stages) async => _db.saveStages(stages);

  @override
  Future<void> delete(String id) async {
    try {
      (_db as dynamic).deleteStage(id);
    } catch (_) {}
  }
}

class SqliteTaskRepository implements TaskRepository {
  SqliteTaskRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Task>> watchByStage(String stageId) async* {
    yield _db.listTasks(stageId: stageId);
    await for (final e in _db.changes) {
      if (e.entityType == 'task') yield _db.listTasks(stageId: stageId);
    }
  }

  @override
  Stream<List<Task>> watchByAssignee(String memberId) async* {
    yield _db.listTasks(assigneeId: memberId);
    await for (final e in _db.changes) {
      if (e.entityType == 'task') {
        yield _db.listTasks(assigneeId: memberId);
      }
    }
  }

  @override
  Stream<List<Task>> watchAll() async* {
    yield _db.listTasks();
    await for (final e in _db.changes) {
      if (e.entityType == 'task') yield _db.listTasks();
    }
  }

  @override
  Future<List<Task>> listByStage(String stageId) async =>
      _db.listTasks(stageId: stageId);

  @override
  Future<List<Task>> listAll() async => _db.listTasks();

  @override
  Future<Task?> get(String id) async => _db.getTask(id);

  @override
  Future<void> save(Task task) async => _db.saveTask(task);

  @override
  Future<void> delete(String id) async {
    try {
      (_db as dynamic).deleteTask(id);
    } catch (_) {}
  }
}

class SqliteJournalRepository implements JournalRepository {
  SqliteJournalRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<JournalEntry>> watchAll({int limit = 50, int offset = 0}) async* {
    yield _db.listJournal(limit: limit, offset: offset);
    await for (final e in _db.changes) {
      if (e.entityType == 'journal') {
        yield _db.listJournal(limit: limit, offset: offset);
      }
    }
  }

  @override
  Future<void> add(JournalEntry entry) async {
    _db.addJournal(entry);
  }
}

class SqliteNeedRepository implements NeedRepository {
  SqliteNeedRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Need>> watchByParent(NeedParentType type, String parentId) async* {
    yield _db.listNeeds(type, parentId);
    await for (final e in _db.changes) {
      if (e.entityType == 'need') yield _db.listNeeds(type, parentId);
    }
  }

  @override
  Future<List<Need>> listByParent(
          NeedParentType type, String parentId) async =>
      _db.listNeeds(type, parentId);

  @override
  Future<void> save(Need need) async => _db.saveNeed(need);

  @override
  Future<void> delete(String id) async {
    try {
      (_db as dynamic).deleteNeed(id);
    } catch (_) {}
  }
}


class SqliteInitiativeRepository implements InitiativeRepository {
  SqliteInitiativeRepository(this._db);
  final AppDatabase _db;

  @override
  Stream<List<Initiative>> watchByStage(String stageId) async* {
    yield _db.listInitiatives(stageId: stageId);
    await for (final e in _db.changes) {
      if (e.entityType == 'initiative') {
        yield _db.listInitiatives(stageId: stageId);
      }
    }
  }

  @override
  Future<Initiative?> get(String id) async => _db.getInitiative(id);

  @override
  Future<void> save(Initiative initiative) async =>
      _db.saveInitiative(initiative);
}
