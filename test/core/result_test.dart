import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/core/errors/app_exception.dart';
import 'package:pilotage/core/result/result.dart';

void main() {
  group('Result', () {
    test('Success carries value', () {
      const r = Success(42);
      expect(r.isSuccess, true);
      expect(r.valueOrNull, 42);
      expect(r.errorMessage, isNull);
    });

    test('Failure carries message', () {
      const r = Failure<int>('oops');
      expect(r.isFailure, true);
      expect(r.valueOrNull, isNull);
      expect(r.errorMessage, 'oops');
    });

    test('guard catches AppException', () async {
      final r = await Result.guard(() async {
        throw const AppException('error.validation', details: 'champ requis');
      });
      expect(r.isFailure, true);
      expect(r.errorMessage, 'champ requis');
    });

    test('guard catches generic', () async {
      final r = await Result.guard(() async {
        throw StateError('boom');
      }, fallback: 'échec');
      expect(r.isFailure, true);
      expect(r.errorMessage, 'échec');
    });

    test('map preserves failure', () {
      const Failure<int> f = Failure('x');
      final mapped = f.map((v) => v * 2);
      expect(mapped.isFailure, true);
    });
  });
}
