import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/core/windows/window_registry.dart';
import 'package:pilotage/core/windows/window_route.dart';
import 'package:pilotage/services/window/window_service.dart';

void main() {
  late WindowRegistry registry;
  late DesktopWindowService service;

  setUp(() {
    registry = WindowRegistry();
    service = DesktopWindowService(registry: registry);
  });

  tearDown(() {
    service.dispose();
    registry.dispose();
  });

  test('open form registers once', () async {
    final r1 = await service.openForm('task', entityId: 't1');
    expect(r1.isSuccess, true);
    expect(service.listOpen().length, 1);

    final r2 = await service.openForm('task', entityId: 't1');
    expect(r2.isSuccess, true);
    expect(service.listOpen().length, 1); // uniqueness
  });

  test('close removes from registry', () async {
    await service.openForm('need', entityId: 'n1');
    final route = WindowRoute.form('need', entityId: 'n1');
    final r = await service.closeWindow(route);
    expect(r.isSuccess, true);
    expect(service.listOpen(), isEmpty);
  });

  test('broadcast emits event', () async {
    final events = <WindowEvent>[];
    final sub = service.events.listen(events.add);
    service.broadcast('data_changed', entityId: 't1');
    await Future<void>.delayed(Duration.zero);
    expect(events.length, 1);
    expect(events.first.type, 'data_changed');
    await sub.cancel();
  });
}
