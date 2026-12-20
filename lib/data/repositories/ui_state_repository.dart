import 'dart:async';

import '../../core/windows/ui_state.dart';
import 'memory_repositories.dart';

abstract class UiStateRepository {
  Stream<UiState> watch();
  Future<UiState> get();
  Future<void> save(UiState state);
}

class MemoryUiStateRepository implements UiStateRepository {
  MemoryUiStateRepository(this._store);

  final MemoryStore _store;
  UiState _state = const UiState();
  final _controller = StreamController<UiState>.broadcast();

  @override
  Stream<UiState> watch() async* {
    yield _state;
    yield* _controller.stream;
  }

  @override
  Future<UiState> get() async => _state;

  @override
  Future<void> save(UiState state) async {
    _state = state;
    // Persist a copy on the shared store for multi-window later
    _store.notify('ui_state', 'main');
    if (!_controller.isClosed) _controller.add(_state);
  }

  void dispose() {
    _controller.close();
  }
}
