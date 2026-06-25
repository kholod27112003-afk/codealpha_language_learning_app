/// Exceptions thrown by the data layer (datasources).
/// These get caught by repositories and converted into [Failure]s
/// before being passed up to the domain/presentation layers.
class DatabaseException implements Exception {
  final String message;
  const DatabaseException([this.message = 'A database error occurred.']);

  @override
  String toString() => 'DatabaseException: $message';
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'A local cache error occurred.']);

  @override
  String toString() => 'CacheException: $message';
}

class NotFoundException implements Exception {
  final String message;
  const NotFoundException([this.message = 'Requested item was not found.']);

  @override
  String toString() => 'NotFoundException: $message';
}
