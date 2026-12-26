import 'package:uuid/uuid.dart';

/// Generates client-side unique identifiers for offline-first synced entities.
abstract interface class IdGenerator {
  /// Returns a newly generated UUID string.
  String newId();
}

/// Production [IdGenerator] backed by RFC 4122 UUID v4 generation.
class UuidIdGenerator implements IdGenerator {
  /// Creates a UUID v4 generator.
  const new();

  static const Uuid _uuid = Uuid();

  @override
  String newId() => _uuid.v4();
}

/// Deterministic [IdGenerator] intended for unit and integration tests.
class SequentialIdGenerator implements IdGenerator {
  /// Creates a sequential UUID generator starting at [start].
  new({int start = 1}) : _next = start;

  int _next;

  @override
  String newId() {
    final value = _next++;
    final tail = value.toString().padLeft(12, '0');
    return '00000000-0000-4000-8000-$tail';
  }
}
