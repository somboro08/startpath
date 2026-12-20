/// Application-level errors with user-facing messages (French keys).
class AppException implements Exception {
  const AppException(this.messageKey, {this.details, this.cause});

  final String messageKey;
  final String? details;
  final Object? cause;

  @override
  String toString() =>
      'AppException($messageKey${details != null ? ': $details' : ''})';
}

class NotFoundException extends AppException {
  const NotFoundException(String entity, String id)
      : super('error.notFound', details: '$entity:$id');
}

class ValidationException extends AppException {
  const ValidationException(String details)
      : super('error.validation', details: details);
}
