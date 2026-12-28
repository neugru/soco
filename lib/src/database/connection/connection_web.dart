import 'package:drift/drift.dart';

/// Web builds run online-only without local Drift SQLite storage.
QueryExecutor openConnection() {
  throw UnsupportedError(
    'Local Drift SQLite storage is disabled on Web builds.',
  );
}
