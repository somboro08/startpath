import 'dart:async';

import '../data/local/local_database.dart';
import '../domain/enums/enums.dart';

abstract class SyncService {
  Stream<SyncState> get state;
  SyncState get current;
  int get pendingCount;
  Future<void> refresh();
  Future<void> setState(SyncState state);
  Future<void> markPending(int count);
}

class MockSyncService implements SyncService {
  MockSyncService([this._current = SyncState.upToDate]);

  SyncState _current;
  final _controller = StreamController<SyncState>.broadcast();
  @override
  int pendingCount = 0;

  @override
  SyncState get current => _current;

  @override
  Stream<SyncState> get state => _controller.stream;

  @override
  Future<void> refresh() async {
    await setState(pendingCount > 0 ? SyncState.pending : SyncState.upToDate);
  }

  @override
  Future<void> setState(SyncState state) async {
    _current = state;
    if (!_controller.isClosed) _controller.add(state);
  }

  @override
  Future<void> markPending(int count) async {
    pendingCount = count;
    await refresh();
  }

  void dispose() {
    _controller.close();
  }
}

/// Local-first queue monitor. It deliberately never reports a remote success:
/// no authenticated sync endpoint/transport is configured in this application.
class LocalSyncService implements SyncService {
  LocalSyncService(this.db) {
    refresh();
    _changes = db.select(db.localRecords).watch().listen((_) => refresh());
  }

  final LocalDatabase db;
  final _controller = StreamController<SyncState>.broadcast();
  late final StreamSubscription<List<LocalRecord>> _changes;
  SyncState _current = SyncState.offline;
  @override
  int pendingCount = 0;

  @override
  SyncState get current => _current;

  @override
  Stream<SyncState> get state => _controller.stream;

  @override
  Future<void> refresh() async {
    pendingCount = await db.pendingSyncCount();
    await setState(SyncState.offline);
  }

  Future<List<LocalRecord>> readyToRetry({DateTime? now, int limit = 100}) =>
      db.eligiblePendingRecords(now: now, limit: limit);

  Future<DateTime> recordFailure(
    String entityType,
    String id,
    Object error, {
    DateTime? now,
  }) async {
    final nextRetry = await db.recordSyncFailure(
      entityType, id, error, now: now,
    );
    await refresh();
    return nextRetry;
  }

  Future<void> acknowledgeRemoteWrite(String entityType, String id) async {
    await db.markRecordSynced(entityType, id);
    await refresh();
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
