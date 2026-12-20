import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/design/typography.dart';

void main() {
  group('AppText', () {
    test('display metrics', () {
      expect(AppText.display.fontSize, 28);
      expect(AppText.display.height, closeTo(36 / 28, 0.01));
      expect(AppText.display.fontWeight, FontWeight.w600);
    });

    test('title metrics', () {
      expect(AppText.title.fontSize, 20);
      expect(AppText.title.height, closeTo(28 / 20, 0.01));
      expect(AppText.title.fontWeight, FontWeight.w600);
    });

    test('heading metrics', () {
      expect(AppText.heading.fontSize, 15);
      expect(AppText.heading.height, closeTo(22 / 15, 0.01));
    });

    test('body metrics', () {
      expect(AppText.body.fontSize, 14);
      expect(AppText.body.height, closeTo(22 / 14, 0.01));
      expect(AppText.body.fontWeight, FontWeight.w400);
    });

    test('ui metrics', () {
      expect(AppText.ui.fontSize, 13);
      expect(AppText.ui.height, closeTo(18 / 13, 0.01));
    });

    test('chrome and caption', () {
      expect(AppText.chrome.fontSize, 12);
      expect(AppText.caption.fontSize, 11);
      expect(AppText.caption.fontWeight, FontWeight.w500);
    });
  });

  group('AppFont', () {
    test('resolve returns a non-empty family', () {
      final family = AppFont.resolve();
      expect(family, isNotEmpty);
    });
  });
}
