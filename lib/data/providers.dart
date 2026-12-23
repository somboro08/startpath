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

/// Use the persistent local queue whenever the database is available.
final syncServiceProvider = Provider<SyncService>((ref) {
  final db = _appDb;
  if (db == null) return MockSyncService();
  final service = LocalSyncService(db);
  ref.onDispose(service.dispose);
  return service;
});

final exportServiceProvider =
    Provider<ExportService>((ref) => LocalPdfExportService());

LocalDatabase? _appDb;
Future<void>? _databaseInitialization;
Object? _databaseInitializationError;

/// Exposes startup database failures instead of silently presenting an empty
/// in-memory project catalog as if SQLite contained no projects.
Object? get databaseInitializationError => _databaseInitializationError;

MemoryStore _memoryFallback(Ref ref) {
  final error = _databaseInitializationError;
  if (error != null && _appDb == null) {
    throw StateError(
      'SQLite est indisponible ; le stockage mémoire temporaire est désactivé '
      'pour éviter de perdre les données. $error',
    );
  }
  return ref.watch(memoryStoreProvider);
}

/// Open and validate the local database before exposing it to repository
/// providers. A failed candidate is closed and never published globally.
Future<void> initLocalDatabase({
  LocalDatabase Function()? databaseFactory,
}) async {
  final current = _appDb;
  if (current != null) {
    try {
      await current.customSelect('SELECT 1').get();
      await current.validateIntegrity();
      _databaseInitializationError = null;
      return;
    } catch (error) {
      _databaseInitializationError = error;
      rethrow;
    }
  }

  final pending = _databaseInitialization;
  if (pending != null) {
    await pending;
    return;
  }

  final initialization = _openAndValidateDatabase(
    databaseFactory ?? LocalDatabase.open,
  );
  _databaseInitialization = initialization;
  try {
    await initialization;
    _databaseInitializationError = null;
  } catch (error) {
    _databaseInitializationError = error;
    rethrow;
  } finally {
    _databaseInitialization = null;
  }
}

Future<void> _openAndValidateDatabase(
  LocalDatabase Function() databaseFactory,
) async {
  final candidate = databaseFactory();
  try {
    await candidate.customSelect('SELECT 1').get();
    await candidate.validateIntegrity();
    _appDb = candidate;
  } catch (_) {
    await candidate.close();
    rethrow;
  }
}

LocalDatabase? get appDatabaseOrNull => _appDb;

final appDatabaseProvider = Provider<LocalDatabase?>((ref) => _appDb);

/// Prefer Drift/SQLite when available, otherwise use in-memory repositories.
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftProjectRepository(db);
  return MemoryProjectRepository(_memoryFallback(ref));
});

final memberRepositoryProvider = Provider<MemberRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftMemberRepository(db);
  return MemoryMemberRepository(_memoryFallback(ref));
});

final stageRepositoryProvider = Provider<StageRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftStageRepository(db);
  return MemoryStageRepository(_memoryFallback(ref));
});

final needRepositoryProvider = Provider<NeedRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftNeedRepository(db);
  return MemoryNeedRepository(_memoryFallback(ref));
});

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftTaskRepository(db);
  return MemoryTaskRepository(_memoryFallback(ref));
});

final commitmentRepositoryProvider = Provider<CommitmentRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftCommitmentRepository(db);
  return MemoryCommitmentRepository(_memoryFallback(ref));
});

final proofRepositoryProvider = Provider<ProofRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftProofRepository(db);
  return MemoryProofRepository(_memoryFallback(ref));
});

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftJournalRepository(db);
  return MemoryJournalRepository(_memoryFallback(ref));
});

final initiativeRepositoryProvider = Provider<InitiativeRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftInitiativeRepository(db);
  return MemoryInitiativeRepository(_memoryFallback(ref));
});

final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftContactRepository(db);
  return MemoryContactRepository(_memoryFallback(ref));
});

final documentRepositoryProvider = Provider<DocumentRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftDocumentRepository(db);
  return MemoryDocumentRepository(_memoryFallback(ref));
});

final bmcRepositoryProvider = Provider<BmcRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftBmcRepository(db);
  return MemoryBmcRepository(_memoryFallback(ref));
});

// --- UI state & windows (P04.3) ---

final windowRegistryProvider = Provider<WindowRegistry>((ref) {
  final registry = WindowRegistry();
  ref.onDispose(registry.dispose);
  return registry;
});

final uiStateRepositoryProvider = Provider<UiStateRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftUiStateRepository(db);
  final repo = MemoryUiStateRepository(_memoryFallback(ref));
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
  final db = _appDb;
  if (db != null) return DriftPitchRepository(db);
  return MemoryPitchRepository(_memoryFallback(ref));
});

final dossierRepositoryProvider = Provider<DossierRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftDossierRepository(db);
  return MemoryDossierRepository(_memoryFallback(ref));
});

final workshopRepositoryProvider = Provider<WorkshopRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftWorkshopRepository(db);
  return MemoryWorkshopRepository(_memoryFallback(ref));
});

final projectMemoryRepositoryProvider = Provider<ProjectMemoryRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftProjectMemoryRepository(db);
  return MemoryProjectMemoryRepository(_memoryFallback(ref));
});

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final db = _appDb;
  if (db != null) return DriftTransactionRepository(db);
  return MemoryTransactionRepository(_memoryFallback(ref));
});
