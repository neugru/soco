import 'package:drift/drift.dart';

/// Fallback connection stub for unsupported platforms.
QueryExecutor openConnection() {
  throw UnsupportedError('Local Drift SQLite storage is not supported here.');
}
