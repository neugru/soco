// Freezed requires explicit class names in factory constructors.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_failure.freezed.dart';

/// Typed domain failure hierarchy with user-safe error messages.
@freezed
sealed class AppFailure with _$AppFailure implements Exception {
  /// User input failed domain validation.
  const factory AppFailure.validation(String message) = ValidationFailure;

  /// Selected equipment combination violates recipe compatibility rules.
  const factory AppFailure.incompatibility(String message) =
      IncompatibilityFailure;

  /// Local persistence failure.
  const factory AppFailure.storage(String message) = StorageFailure;

  /// JSON import payload failed schema or referential validation.
  const factory AppFailure.importFormat(String message) = ImportFormatFailure;

  /// Network connectivity or remote transport failure.
  const factory AppFailure.network(String message) = NetworkFailure;

  /// Authentication or authorization failure.
  const factory AppFailure.auth(String message) = AuthFailure;

  /// Synchronization conflict failure.
  const factory AppFailure.conflict(String message) = ConflictFailure;
}
