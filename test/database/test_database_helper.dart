import 'package:drift/native.dart';
import 'package:soco/src/database/app_database.dart';

/// Opens an isolated in-memory Drift SQLite database for automated tests.
AppDatabase openTestDatabase() => AppDatabase(NativeDatabase.memory());
