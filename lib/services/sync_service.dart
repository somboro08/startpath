import 'dart:async';

import '../domain/enums/enums.dart';

abstract class SyncService {
  Stream<SyncState> get state;
  SyncState get current;
  Future<void> setState(SyncState state);
  Future<void> markPending(int count);
}

class MockSyncService implements SyncService {
  MockSyncService([this._current = SyncState.upToDate]);

  SyncState _current;
  final _controller = StreamController<SyncState>.broadcast();
  int pendingCount = 0;

  @override
  SyncState get current => _current;

  @override
  Stream<SyncState> get state => _controller.stream;

  @override
  Future<void> setState(SyncState state) async {
    _current = state;
    _controller.add(state);
  }

  @override
  Future<void> markPending(int count) async {
    pendingCount = count;
    await setState(count > 0 ? SyncState.pending : SyncState.upToDate);
  }

  void dispose() {
    _controller.close();
  }
}
