import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Opens the persistent local SQLite database on native mobile and desktop
/// platforms inside the application support directory.
QueryExecutor openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, 'soco.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
