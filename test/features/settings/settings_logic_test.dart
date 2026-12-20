import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/core/windows/ui_state.dart';

void main() {
  test('UiState zoom clamp intent via copyWith', () {
    const s = UiState(zoom: 1.0);
    final up = s.copyWith(zoom: 1.4);
    expect(up.zoom, 1.4);
    final down = s.copyWith(zoom: 0.8);
    expect(down.zoom, 0.8);
  });

  test('reduceAnimations flag', () {
    const s = UiState();
    expect(s.reduceAnimations, false);
    final s2 = s.copyWith(reduceAnimations: true);
    expect(s2.reduceAnimations, true);
  });
}
