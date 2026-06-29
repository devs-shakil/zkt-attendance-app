class ZKException implements Exception {
  final String message;
  final dynamic cause;
  const ZKException(this.message, [this.cause]);

  @override
  String toString() => 'ZKException: $message${cause != null ? ' ($cause)' : ''}';
}

class ExportException implements Exception {
  final String message;
  const ExportException(this.message);

  @override
  String toString() => 'ExportException: $message';
}

class DatabaseException implements Exception {
  final String message;
  const DatabaseException(this.message);

  @override
  String toString() => 'DatabaseException: $message';
}
