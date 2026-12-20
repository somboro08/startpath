import '../errors/app_exception.dart';

/// Explicit success / failure without throwing across UI boundaries.
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;

  T? get valueOrNull => switch (this) {
        Success(:final value) => value,
        Failure() => null,
      };

  String? get errorMessage => switch (this) {
        Success() => null,
        Failure(:final message) => message,
      };

  R when<R>({
    required R Function(T value) success,
    required R Function(String message, Object? cause) failure,
  }) {
    return switch (this) {
      Success(:final value) => success(value),
      Failure(:final message, :final cause) => failure(message, cause),
    };
  }

  Result<R> map<R>(R Function(T value) transform) {
    return switch (this) {
      Success(:final value) => Success(transform(value)),
      Failure(:final message, :final cause) => Failure(message, cause: cause),
    };
  }

  static Future<Result<T>> guard<T>(Future<T> Function() run,
      {String fallback = 'Une erreur est survenue.'}) async {
    try {
      return Success(await run());
    } on AppException catch (e) {
      return Failure(e.details ?? e.messageKey, cause: e);
    } catch (e, st) {
      return Failure(fallback, cause: e, stackTrace: st);
    }
  }

  static Result<T> guardSync<T>(T Function() run,
      {String fallback = 'Une erreur est survenue.'}) {
    try {
      return Success(run());
    } on AppException catch (e) {
      return Failure(e.details ?? e.messageKey, cause: e);
    } catch (e, st) {
      return Failure(fallback, cause: e, stackTrace: st);
    }
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

final class Failure<T> extends Result<T> {
  const Failure(this.message, {this.cause, this.stackTrace});
  final String message;
  final Object? cause;
  final StackTrace? stackTrace;
}
