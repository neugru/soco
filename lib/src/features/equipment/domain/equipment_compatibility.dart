import 'package:meta/meta.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/features/equipment/domain/equipment.dart';

/// Result of checking whether a candidate [Equipment] item can be attached to
/// a recipe alongside already-selected equipment.
@immutable
class CompatibilityResult {
  /// Creates an allowed result.
  const new allowed() : isAllowed = true, blockReason = null;

  /// Creates a blocked result with a user-facing [blockReason].
  const new blocked(String reason) : isAllowed = false, blockReason = reason;

  /// Whether the candidate equipment can be added.
  final bool isAllowed;

  /// Human-readable reason explaining why selection is blocked, or `null`.
  final String? blockReason;
}

/// Pure domain validator enforcing Soco's recipe equipment compatibility rules:
///
/// - Exact duplicate `equipment.id` is always blocked.
/// - `all_in_one` is mutually exclusive with every other item (including
///   another `all_in_one`).
/// - Without `all_in_one`, allow at most one brew device
///   (`espresso_machine` or `brewer`, mutually exclusive) and at most one
///   `grinder`.
abstract final class EquipmentCompatibility {
  /// Evaluates whether [candidate] may be attached given [selected].
  static CompatibilityResult checkCandidate({
    required List<Equipment> selected,
    required Equipment candidate,
  }) {
    if (selected.any((item) => item.id == candidate.id)) {
      return const CompatibilityResult.blocked('Already added to this recipe.');
    }

    if (selected.any((item) => item.type == EquipmentType.allInOne)) {
      return const CompatibilityResult.blocked(
        'Unavailable — All-in-One already selected.',
      );
    }

    if (candidate.type == EquipmentType.allInOne && selected.isNotEmpty) {
      return const CompatibilityResult.blocked(
        'Unavailable — All-in-One cannot be combined with other equipment.',
      );
    }

    if (candidate.type == EquipmentType.grinder &&
        selected.any((item) => item.type == EquipmentType.grinder)) {
      return const CompatibilityResult.blocked(
        'Unavailable — Grinder already selected.',
      );
    }

    if (candidate.type.isBrewDevice) {
      for (final existing in selected) {
        if (existing.type == EquipmentType.espressoMachine) {
          return const CompatibilityResult.blocked(
            'Unavailable — Espresso Machine already selected.',
          );
        }
        if (existing.type == EquipmentType.brewer) {
          return const CompatibilityResult.blocked(
            'Unavailable — Brewer already selected.',
          );
        }
      }
    }

    return const CompatibilityResult.allowed();
  }

  /// Validates an entire [selected] equipment list for a recipe before
  /// persistence, returning an [IncompatibilityFailure] if any rule is broken.
  static AppFailure? validateSelection(List<Equipment> selected) {
    final accepted = <Equipment>[];
    for (final candidate in selected) {
      final result = checkCandidate(selected: accepted, candidate: candidate);
      if (!result.isAllowed) {
        return IncompatibilityFailure(
          result.blockReason ?? 'Incompatible equipment selection.',
        );
      }
      accepted.add(candidate);
    }
    return null;
  }
}
