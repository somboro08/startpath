import 'dart:async';

import 'window_route.dart';

/// Registry of currently open windows (key = WindowRoute.key).
/// Full multi-window infra arrives in 06b; this is the contract.
class WindowRegistry {
  final _open = <String, WindowRoute>{};
  final _controller = StreamController<List<WindowRoute>>.broadcast();

  Stream<List<WindowRoute>> get changes => _controller.stream;

  List<WindowRoute> get openWindows => _open.values.toList();

  bool isOpen(WindowRoute route) => _open.containsKey(route.key);

  WindowRoute? get(String key) => _open[key];

  /// Register a window. Returns false if already open (caller should focus).
  bool register(WindowRoute route) {
    if (_open.containsKey(route.key)) return false;
    _open[route.key] = route;
    _emit();
    return true;
  }

  void unregister(WindowRoute route) {
    _open.remove(route.key);
    _emit();
  }

  void unregisterByKey(String key) {
    _open.remove(key);
    _emit();
  }

  void clear() {
    _open.clear();
    _emit();
  }

  void _emit() {
    if (!_controller.isClosed) {
      _controller.add(openWindows);
    }
  }

  void dispose() {
    _controller.close();
  }
}
