import 'package:soco/src/features/beans/domain/bean.dart';

/// Persistence contract for reusable coffee beans.
abstract interface class BeanRepository {
  /// Watches non-deleted beans ordered by roaster and name.
  Stream<List<Bean>> watchAll({bool includeArchived = false});

  /// Watches a single non-deleted bean by [id].
  Stream<Bean?> watchById(String id);

  /// Creates or updates [bean].
  Future<void> save(Bean bean);

  /// Updates the [archived] flag on the bean identified by [id].
  Future<void> setArchived(String id, {required bool archived});

  /// Soft-deletes the bean identified by [id].
  Future<void> softDelete(String id);
}
