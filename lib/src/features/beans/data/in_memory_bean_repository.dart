import 'package:soco/src/core/data/in_memory_soco_store.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/domain/bean_repository.dart';

/// In-memory [BeanRepository] backed by [InMemorySocoStore].
class InMemoryBeanRepository implements BeanRepository {
  /// Creates an [InMemoryBeanRepository] backed by [_store].
  new(this._store);

  final InMemorySocoStore _store;

  @override
  Stream<List<Bean>> watchAll({bool includeArchived = false}) {
    return _store.watch(() {
      final list =
          _store.beans.values.where((bean) {
            if (bean.deletedAt != null) return false;
            if (!includeArchived && bean.archived) return false;
            return true;
          }).toList()..sort((a, b) {
            final byRoaster = a.roaster.toLowerCase().compareTo(
              b.roaster.toLowerCase(),
            );
            if (byRoaster != 0) return byRoaster;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
      return list;
    });
  }

  @override
  Stream<Bean?> watchById(String id) {
    return _store.watch(() {
      final bean = _store.beans[id];
      if (bean == null || bean.deletedAt != null) return null;
      return bean;
    });
  }

  @override
  Future<void> save(Bean bean) async {
    final validation = bean.validate();
    if (validation != null) throw validation;
    _store.beans[bean.id] = bean.copyWith(updatedAt: DateTime.now().toUtc());
    _store.notify();
  }

  @override
  Future<void> setArchived(String id, {required bool archived}) async {
    final existing = _store.beans[id];
    if (existing == null || existing.deletedAt != null) return;
    _store.beans[id] = existing.copyWith(
      archived: archived,
      updatedAt: DateTime.now().toUtc(),
    );
    _store.notify();
  }

  @override
  Future<void> softDelete(String id) async {
    final existing = _store.beans[id];
    if (existing == null || existing.deletedAt != null) return;
    final now = DateTime.now().toUtc();
    _store.beans[id] = existing.copyWith(deletedAt: now, updatedAt: now);
    _store.notify();
  }
}
