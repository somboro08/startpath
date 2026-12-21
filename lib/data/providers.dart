import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/windows/ui_state.dart';
import '../core/windows/window_registry.dart';
import '../services/services.dart';
import '../services/window/window_service.dart';
import 'local/drift_repositories.dart';
import 'local/local_database.dart';
import 'repositories/memory_repositories.dart';
import 'repositories/repository_interfaces.dart';
import 'repositories/ui_state_repository.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final generationServiceProvider =
    Provider<GenerationService>((ref) => MockGenerationService());

final syncServiceProvider =
    Provider<SyncService>((ref) => MockSyncService());

final exportServiceProvider =
    Provider<ExportService>((ref) => MockExportService());

LocalDatabase? _localDb;

/// Open the local Drift database before runApp.
Future<void> initLocalDatabase() async {
  _localDb ??= LocalDatabase.open();
  await _localDb!.customSelect('SELECT 1').get();
}

LocalDatabase? get localDatabaseOrNull => _localDb;

final localDatabaseProvider = Provider<LocalDatabase?>((ref) => _localDb);

/// Use persistent Drift repositories when the local database is initialized.
/// Memory repositories remain available for isolated tests and fallback use.
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryProjectRepository(ref.watch(memoryStoreProvider))
      : DriftProjectRepository(db);
});

final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryMemberRepository(ref.watch(memoryStoreProvider))
      : DriftMemberRepository(db);
});

final stageRepositoryProvider = Provider<StageRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryStageRepository(ref.watch(memoryStoreProvider))
      : DriftStageRepository(db);
});

final needRepositoryProvider = Provider<NeedRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryNeedRepository(ref.watch(memoryStoreProvider))
      : DriftNeedRepository(db);
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryTaskRepository(ref.watch(memoryStoreProvider))
      : DriftTaskRepository(db);
});

final commitmentRepositoryProvider = Provider<CommitmentRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryCommitmentRepository(ref.watch(memoryStoreProvider))
      : DriftCommitmentRepository(db);
});

final proofRepositoryProvider = Provider<ProofRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryProofRepository(ref.watch(memoryStoreProvider))
      : DriftProofRepository(db);
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryJournalRepository(ref.watch(memoryStoreProvider))
      : DriftJournalRepository(db);
});

final initiativeRepositoryProvider = Provider<InitiativeRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryInitiativeRepository(ref.watch(memoryStoreProvider))
      : DriftInitiativeRepository(db);
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryContactRepository(ref.watch(memoryStoreProvider))
      : DriftContactRepository(db);
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryDocumentRepository(ref.watch(memoryStoreProvider))
      : DriftDocumentRepository(db);
});

final bmcRepositoryProvider = Provider<BmcRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryBmcRepository(ref.watch(memoryStoreProvider))
      : DriftBmcRepository(db);
});

// --- UI state & windows ---

final windowRegistryProvider = Provider<WindowRegistry>((ref) {
  final registry = WindowRegistry();
  ref.onDispose(registry.dispose);
  return registry;
});

final uiStateRepositoryProvider = Provider<UiStateRepository>((ref) {
  final db = _localDb;
  if (db != null) return DriftUiStateRepository(db);
  final repo = MemoryUiStateRepository(ref.watch(memoryStoreProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

final uiStateProvider = StreamProvider<UiState>((ref) {
  return ref.watch(uiStateRepositoryProvider).watch();
});

final windowServiceProvider = Provider<WindowService>((ref) {
  final service = DesktopWindowService(
    registry: ref.watch(windowRegistryProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final pitchRepositoryProvider = Provider<PitchRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryPitchRepository(ref.watch(memoryStoreProvider))
      : DriftPitchRepository(db);
});

final dossierRepositoryProvider = Provider<DossierRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryDossierRepository(ref.watch(memoryStoreProvider))
      : DriftDossierRepository(db);
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final db = _localDb;
  return db == null
      ? MemoryTransactionRepository(ref.watch(memoryStoreProvider))
      : DriftTransactionRepository(db);
});
