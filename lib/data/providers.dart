import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/clock.dart';
import '../core/windows/ui_state.dart';
import '../core/windows/window_registry.dart';
import '../services/services.dart';
import '../services/window/window_service.dart';
import 'repositories/memory_repositories.dart';
import 'local/local_database.dart';
import 'local/drift_repositories.dart';
import 'repositories/repository_interfaces.dart';
import 'repositories/ui_state_repository.dart';

final clockProvider = Provider<Clock>((ref) => const SystemClock());

final generationServiceProvider =
    Provider<GenerationService>((ref) => MockGenerationService());

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  final database = LocalDatabase.open();
  ref.onDispose(database.close);
  return database;
});

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = LocalSyncService(ref.watch(localDatabaseProvider));
  ref.onDispose(service.dispose);
  return service;
});

final exportServiceProvider =
    Provider<ExportService>((ref) => MockExportService());

final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  return DriftProjectRepository(ref.watch(localDatabaseProvider));
});

final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  return DriftMemberRepository(ref.watch(localDatabaseProvider));
});

final stageRepositoryProvider = Provider<StageRepository>((ref) {
  return DriftStageRepository(ref.watch(localDatabaseProvider));
});

final needRepositoryProvider = Provider<NeedRepository>((ref) {
  return DriftNeedRepository(ref.watch(localDatabaseProvider));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return DriftTaskRepository(ref.watch(localDatabaseProvider));
});

final commitmentRepositoryProvider = Provider<CommitmentRepository>((ref) {
  return DriftCommitmentRepository(ref.watch(localDatabaseProvider));
});

final proofRepositoryProvider = Provider<ProofRepository>((ref) {
  return DriftProofRepository(ref.watch(localDatabaseProvider));
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return DriftJournalRepository(ref.watch(localDatabaseProvider));
});

final initiativeRepositoryProvider = Provider<InitiativeRepository>((ref) {
  return DriftInitiativeRepository(ref.watch(localDatabaseProvider));
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  return DriftContactRepository(ref.watch(localDatabaseProvider));
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  return DriftDocumentRepository(ref.watch(localDatabaseProvider));
});

final bmcRepositoryProvider = Provider<BmcRepository>((ref) {
  return DriftBmcRepository(ref.watch(localDatabaseProvider));
});

// --- UI state & windows (P04.3) ---

final windowRegistryProvider = Provider<WindowRegistry>((ref) {
  final registry = WindowRegistry();
  ref.onDispose(registry.dispose);
  return registry;
});

final uiStateRepositoryProvider = Provider<UiStateRepository>((ref) {
  final repo = DriftUiStateRepository(ref.watch(localDatabaseProvider));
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
  return DriftPitchRepository(ref.watch(localDatabaseProvider));
});

final dossierRepositoryProvider = Provider<DossierRepository>((ref) {
  return DriftDossierRepository(ref.watch(localDatabaseProvider));
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return DriftTransactionRepository(ref.watch(localDatabaseProvider));
});
