import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/windows/ui_state.dart';
import '../core/windows/window_registry.dart';
import '../services/services.dart';
import '../services/window/window_service.dart';
import 'db/app_database.dart';
import 'repositories/memory_repositories.dart';
import 'repositories/repository_interfaces.dart';
import 'repositories/sqlite_repositories.dart';
import 'repositories/ui_state_repository.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final generationServiceProvider =
    Provider<GenerationService>((ref) => MockGenerationService());

final syncServiceProvider =
    Provider<SyncService>((ref) => MockSyncService());

final exportServiceProvider =
    Provider<ExportService>((ref) => LocalPdfExportService());

/// Opened once in [main] before runApp. Null until ready.
AppDatabase? _appDb;

/// Call from main() after WidgetsFlutterBinding.ensureInitialized().
Future<void> initLocalDatabase() async {
  _appDb ??= await AppDatabase.open();
}

AppDatabase? get appDatabaseOrNull => _appDb;

final appDatabaseProvider = Provider<AppDatabase?>((ref) => _appDb);

/// Prefer SQLite when available, otherwise in-memory (tests / fallback).
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final db = _appDb;
  if (db != null) return SqliteProjectRepository(db);
  return MemoryProjectRepository(ref.watch(memoryStoreProvider));
});

final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  final db = _appDb;
  if (db != null) return SqliteMemberRepository(db);
  return MemoryMemberRepository(ref.watch(memoryStoreProvider));
});

final stageRepositoryProvider = Provider<StageRepository>((ref) {
  final db = _appDb;
  if (db != null) return SqliteStageRepository(db);
  return MemoryStageRepository(ref.watch(memoryStoreProvider));
});

final needRepositoryProvider = Provider<NeedRepository>((ref) {
  final db = _appDb;
  if (db != null) return SqliteNeedRepository(db);
  return MemoryNeedRepository(ref.watch(memoryStoreProvider));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final db = _appDb;
  if (db != null) return SqliteTaskRepository(db);
  return MemoryTaskRepository(ref.watch(memoryStoreProvider));
});

final commitmentRepositoryProvider = Provider<CommitmentRepository>((ref) {
  return MemoryCommitmentRepository(ref.watch(memoryStoreProvider));
});

final proofRepositoryProvider = Provider<ProofRepository>((ref) {
  return MemoryProofRepository(ref.watch(memoryStoreProvider));
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final db = _appDb;
  if (db != null) return SqliteJournalRepository(db);
  return MemoryJournalRepository(ref.watch(memoryStoreProvider));
});

final initiativeRepositoryProvider = Provider<InitiativeRepository>((ref) {
  final db = _appDb;
  if (db != null) return SqliteInitiativeRepository(db);
  return MemoryInitiativeRepository(ref.watch(memoryStoreProvider));
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return MemoryContactRepository(ref.watch(memoryStoreProvider));
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return MemoryDocumentRepository(ref.watch(memoryStoreProvider));
});

final bmcRepositoryProvider = Provider<BmcRepository>((ref) {
  return MemoryBmcRepository(ref.watch(memoryStoreProvider));
});

// --- UI state & windows (P04.3) ---

final windowRegistryProvider = Provider<WindowRegistry>((ref) {
  final registry = WindowRegistry();
  ref.onDispose(registry.dispose);
  return registry;
});

final uiStateRepositoryProvider = Provider<UiStateRepository>((ref) {
  final repo = MemoryUiStateRepository(ref.watch(memoryStoreProvider));
  ref.onDispose(repo.dispose);
  return repo;
});

final uiStateProvider = StreamProvider<UiState>((ref) {
  return ref.watch(uiStateRepositoryProvider).watch();
});

// --- Window service (P06b) ---

final windowServiceProvider = Provider<WindowService>((ref) {
  final service = DesktopWindowService(
    registry: ref.watch(windowRegistryProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

final pitchRepositoryProvider = Provider<PitchRepository>((ref) {
  return MemoryPitchRepository(ref.watch(memoryStoreProvider));
});

final dossierRepositoryProvider = Provider<DossierRepository>((ref) {
  return MemoryDossierRepository(ref.watch(memoryStoreProvider));
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return MemoryTransactionRepository(ref.watch(memoryStoreProvider));
});
