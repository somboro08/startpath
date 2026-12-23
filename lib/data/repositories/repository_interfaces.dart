import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';

/// Data-change event emitted after writes (for multi-window sync later).
class DataChangedEvent {
  const DataChangedEvent(this.entityType, this.id);

  final String entityType;
  final String id;
}

abstract class ProjectRepository {
  Stream<Project?> watchCurrent();
  Future<Project?> getCurrent();
  /// All projects (local DB). Used by the startup picker.
  Stream<List<Project>> watchAll();
  Future<List<Project>> listAll();
  /// Persist project. If [makeCurrent] is true, it becomes the active project.
  Future<void> save(Project project, {bool makeCurrent = true});
  /// Switch the active project without deleting others.
  Future<void> setCurrent(String projectId);
}

abstract class MemberRepository {
  Stream<List<Member>> watchByProject(String projectId);
  Future<List<Member>> listByProject(String projectId);
  Future<Member?> get(String id);
  Future<void> save(Member member);
  Future<void> delete(String id);
}

abstract class StageRepository {
  Stream<List<Stage>> watchByProject(String projectId);
  Future<List<Stage>> listByProject(String projectId);
  Future<Stage?> get(String id);
  Future<void> save(Stage stage);
  Future<void> saveAll(List<Stage> stages);
  Future<void> delete(String id);
}

abstract class NeedRepository {
  Stream<List<Need>> watchByParent(NeedParentType type, String parentId);
  Future<List<Need>> listByParent(NeedParentType type, String parentId);
  Future<void> save(Need need);
  Future<void> delete(String id);
}

abstract class TaskRepository {
  Stream<List<Task>> watchByStage(String stageId);
  Stream<List<Task>> watchByAssignee(String memberId);
  /// All tasks for the current project context (local DB is single-app).
  Stream<List<Task>> watchAll();
  Future<List<Task>> listByStage(String stageId);
  Future<List<Task>> listAll();
  Future<Task?> get(String id);
  Future<void> save(Task task);
  Future<void> delete(String id);
}

abstract class CommitmentRepository {
  Stream<Commitment?> watchForMemberWeek(String memberId, DateTime weekStart);
  Future<Commitment?> getForMemberWeek(String memberId, DateTime weekStart);
  Future<void> save(Commitment commitment);
}

abstract class ProofRepository {
  Stream<List<Proof>> watchByTask(String taskId);
  Future<void> save(Proof proof);
}

abstract class JournalRepository {
  Stream<List<JournalEntry>> watchByProject(String projectId, {int limit = 50, int offset = 0});
  Stream<List<JournalEntry>> watchAll({int limit = 50, int offset = 0});
  Future<void> add(JournalEntry entry);
}

abstract class InitiativeRepository {
  Stream<List<Initiative>> watchAll();
  Stream<List<Initiative>> watchByStage(String stageId);
  Future<Initiative?> get(String id);
  Future<void> save(Initiative initiative);
}

abstract class ContactRepository {
  Stream<List<Contact>> watchByProject(String projectId);
  Stream<List<Contact>> watchAll();
  Future<Contact?> get(String id);
  Future<void> save(Contact contact);
  Future<void> delete(String id);
}

abstract class DocumentRepository {
  Stream<List<Document>> watchByProject(String projectId);
  Stream<List<Document>> watchAll();
  Future<Document?> get(String id);
  Future<void> save(Document document);
  Future<void> delete(String id);
}

abstract class BmcRepository {
  Stream<List<BmcVersion>> watchByProject(String projectId);
  Future<void> save(BmcVersion version);
}

abstract class PitchRepository {
  Stream<List<Pitch>> watchByProject(String projectId);
  Stream<List<Pitch>> watchAll();
  Future<Pitch?> get(String id);
  Future<void> save(Pitch pitch);
  Future<void> delete(String id);
}

abstract class DossierRepository {
  Stream<List<Dossier>> watchByProject(String projectId);
  Stream<List<Dossier>> watchAll();
  Future<Dossier?> get(String id);
  Future<void> save(Dossier dossier);
  Future<void> delete(String id);
}

abstract class TransactionRepository {
  /// Transactions explicitly owned by [projectId]. Legacy unassigned records
  /// are intentionally excluded from project views.
  Stream<List<Transaction>> watchByProject(String projectId);
  Stream<List<Transaction>> watchAll();
  Future<void> save(Transaction tx);
  Future<void> delete(String id);
}

abstract class WorkshopRepository {
  Stream<List<WorkshopSession>> watchByProject(String projectId);
  Future<WorkshopSession?> get(String id);
  Future<void> save(WorkshopSession session);
  Future<void> delete(String id);
}

abstract class ProjectMemoryRepository {
  Stream<List<ProjectMemoryEntry>> watchByProject(String projectId);
  Future<ProjectMemoryEntry?> get(String id);
  Future<void> save(ProjectMemoryEntry entry);
  Future<void> delete(String id);
}
