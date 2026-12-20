import 'dart:async';

import '../../core/result/result.dart';
import '../../core/windows/window_route.dart';
import '../../core/windows/window_registry.dart';
import '../../domain/enums/enums.dart';

/// Single entry point for opening / focusing / closing windows.
/// Screens never touch the multi-window package directly.
abstract class WindowService {
  Future<Result<void>> openMain();
  Future<Result<void>> openDocument(String entityType, String entityId,
      {Map<String, dynamic> args});
  Future<Result<void>> openForm(String entityType,
      {String? entityId,
      String? parentWindowId,
      Map<String, dynamic> args});
  Future<Result<void>> openAssistant({Map<String, dynamic> args});
  Future<Result<void>> openSettings();
  Future<Result<void>> focusIfOpen(WindowRoute route);
  Future<Result<void>> closeWindow(WindowRoute route);
  List<WindowRoute> listOpen();
  void broadcast(String eventType, {String? entityId});
  Stream<WindowEvent> get events;
}

class WindowEvent {
  const WindowEvent(this.type, {this.entityId, this.route});
  final String type;
  final String? entityId;
  final WindowRoute? route;
}

/// Desktop implementation that registers routes in [WindowRegistry].
/// Real OS windows arrive when desktop_multi_window is wired; until then
/// we surface forms as full-screen routes via a navigator key callback.
class DesktopWindowService implements WindowService {
  DesktopWindowService({
    required WindowRegistry registry,
    this.onPresent,
  }) : _registry = registry;

  final WindowRegistry _registry;
  final void Function(WindowRoute route)? onPresent;
  final _events = StreamController<WindowEvent>.broadcast();

  @override
  Stream<WindowEvent> get events => _events.stream;

  @override
  List<WindowRoute> listOpen() => _registry.openWindows;

  Future<Result<void>> _open(WindowRoute route) async {
    return Result.guard(() async {
      if (_registry.isOpen(route)) {
        await focusIfOpen(route);
        return;
      }
      final registered = _registry.register(route);
      if (!registered) {
        await focusIfOpen(route);
        return;
      }
      onPresent?.call(route);
      _events.add(WindowEvent('opened', route: route));
    }, fallback: 'Impossible d\'ouvrir la fenêtre.');
  }

  @override
  Future<Result<void>> openMain() => _open(WindowRoute.main());

  @override
  Future<Result<void>> openDocument(String entityType, String entityId,
          {Map<String, dynamic> args = const {}}) =>
      _open(WindowRoute.document(entityType, entityId, args));

  @override
  Future<Result<void>> openForm(String entityType,
          {String? entityId,
          String? parentWindowId,
          Map<String, dynamic> args = const {}}) =>
      _open(WindowRoute.form(entityType, entityId: entityId, args: {
        ...args,
        if (parentWindowId != null) 'parentWindowId': parentWindowId,
      }));

  @override
  Future<Result<void>> openAssistant(
          {Map<String, dynamic> args = const {}}) =>
      _open(WindowRoute.assistant(args));

  @override
  Future<Result<void>> openSettings() => _open(WindowRoute.settings());

  @override
  Future<Result<void>> focusIfOpen(WindowRoute route) async {
    return Result.guard(() async {
      if (!_registry.isOpen(route)) {
        throw StateError('Fenêtre non ouverte: ${route.key}');
      }
      onPresent?.call(route);
      _events.add(WindowEvent('focused', route: route));
    }, fallback: 'Impossible de mettre la fenêtre au premier plan.');
  }

  @override
  Future<Result<void>> closeWindow(WindowRoute route) async {
    return Result.guard(() async {
      _registry.unregister(route);
      _events.add(WindowEvent('closed', route: route));
    }, fallback: 'Impossible de fermer la fenêtre.');
  }

  @override
  void broadcast(String eventType, {String? entityId}) {
    _events.add(WindowEvent(eventType, entityId: entityId));
  }

  void dispose() {
    _events.close();
  }
}
