import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/design/colors.dart';

void main() {
  group('AppColors', () {
    test('ink scale is defined', () {
      expect(AppColors.ink950.value, 0xFF0B0F14);
      expect(AppColors.ink900.value, 0xFF11161C);
      expect(AppColors.ink50.value, 0xFFF3F5F7);
      expect(AppColors.paper.value, 0xFFFFFFFF);
    });

    test('blue is reserved for primary actions', () {
      expect(AppColors.blue600.value, 0xFF2D5BFF);
      expect(AppColors.blue700.value, 0xFF2449D6);
      expect(AppColors.blue800.value, 0xFF1C3AAD);
    });

    test('surface aliases match ink scale', () {
      expect(AppColors.chromeSurface, AppColors.ink50);
      expect(AppColors.contentSurface, AppColors.paper);
      expect(AppColors.statusSurface, AppColors.ink100);
      expect(AppColors.selectionBackground, AppColors.ink100);
      expect(AppColors.selectionMarker, AppColors.ink950);
    });

    test('danger is present', () {
      expect(AppColors.danger600.value, 0xFFB4443C);
    });
  });
}
