import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/core/windows/windows.dart';
import 'package:pilotage/domain/enums/enums.dart';

void main() {
  group('WindowRoute', () {
    test('key uniqueness by type + entity', () {
      final a = WindowRoute.form('task', entityId: 't1');
      final b = WindowRoute.form('task', entityId: 't1');
      final c = WindowRoute.form('task', entityId: 't2');
      expect(a.key, b.key);
      expect(a.key, isNot(c.key));
      expect(a, b);
    });

    test('serialization round-trip', () {
      final route = WindowRoute.document('bmc', 'v2', {'tab': 'overview'});
      final json = route.toJson();
      final restored = WindowRoute.fromJson(json);
      expect(restored.type, WindowType.document);
      expect(restored.entityType, 'bmc');
      expect(restored.entityId, 'v2');
      expect(restored.arguments['tab'], 'overview');
      expect(restored.key, route.key);
    });

    test('factories', () {
      expect(WindowRoute.main().type, WindowType.main);
      expect(WindowRoute.settings().type, WindowType.settings);
      expect(WindowRoute.assistant().type, WindowType.assistant);
    });
  });

  group('WindowRegistry', () {
    late WindowRegistry registry;

    setUp(() => registry = WindowRegistry());
    tearDown(() => registry.dispose());

    test('register and uniqueness', () {
      final route = WindowRoute.form('task', entityId: 't1');
      expect(registry.register(route), true);
      expect(registry.register(route), false); // already open
      expect(registry.isOpen(route), true);
      expect(registry.openWindows.length, 1);
    });

    test('unregister', () {
      final route = WindowRoute.form('need', entityId: 'n1');
      registry.register(route);
      registry.unregister(route);
      expect(registry.isOpen(route), false);
    });
  });

  group('UiState', () {
    test('defaults and copyWith', () {
      const s = UiState();
      expect(s.zoom, 1.0);
      expect(s.density, UiDensity.comfortable);
      final s2 = s.copyWith(zoom: 1.25, reduceAnimations: true);
      expect(s2.zoom, 1.25);
      expect(s2.reduceAnimations, true);
      expect(s2.density, UiDensity.comfortable);
    });

    test('json round-trip', () {
      const s = UiState(
        zoom: 1.1,
        density: UiDensity.compact,
        openTabs: ['home', 'roadmap'],
        windowBounds: {'form': '100,100,560,640'},
      );
      final restored = UiState.fromJson(s.toJson());
      expect(restored.zoom, 1.1);
      expect(restored.density, UiDensity.compact);
      expect(restored.openTabs, ['home', 'roadmap']);
      expect(restored.windowBounds['form'], '100,100,560,640');
    });
  });
}
