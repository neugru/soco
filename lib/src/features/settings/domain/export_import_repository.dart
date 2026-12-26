import 'package:soco/src/features/settings/domain/export_bundle.dart';

/// Persistence contract for full JSON data export, validated import, and local
/// data wipe.
abstract interface class ExportImportRepository {
  /// Exports all active records (plus any soft-deleted referenced equipment
  /// or settings needed for referential integrity) into an [ExportBundle].
  Future<ExportBundle> exportBundle();

  /// Serializes [exportBundle] into pretty-printed JSON.
  Future<String> exportJsonString();

  /// Validates and parses [rawJson] without modifying stored data.
  ExportBundle validateAndParseJson(String rawJson);

  /// Validates [rawJson] and applies it atomically using [strategy].
  Future<ImportSummary> importJsonString(
    String rawJson, {
    required ImportStrategy strategy,
  });

  /// Permanently removes all local data on this device.
  Future<void> clearAllLocalData();
}
