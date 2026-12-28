// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repository_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provides client-side UUID generation across repositories and controllers.

@ProviderFor(idGenerator)
final idGeneratorProvider = IdGeneratorProvider._();

/// Provides client-side UUID generation across repositories and controllers.

final class IdGeneratorProvider
    extends $FunctionalProvider<IdGenerator, IdGenerator, IdGenerator>
    with $Provider<IdGenerator> {
  /// Provides client-side UUID generation across repositories and controllers.
  IdGeneratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'idGeneratorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$idGeneratorHash();

  @$internal
  @override
  $ProviderElement<IdGenerator> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IdGenerator create(Ref ref) {
    return idGenerator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IdGenerator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IdGenerator>(value),
    );
  }
}

String _$idGeneratorHash() => r'd55eadccc5a017e0c06fc9f75a5620e9b9ae0ab8';

/// Provides the current application synchronization status.
///
/// Defaults to [SyncStatus.localOnly] until cloud sync is wired in Phase 7.

@ProviderFor(syncStatus)
final syncStatusProvider = SyncStatusProvider._();

/// Provides the current application synchronization status.
///
/// Defaults to [SyncStatus.localOnly] until cloud sync is wired in Phase 7.

final class SyncStatusProvider
    extends $FunctionalProvider<SyncStatus, SyncStatus, SyncStatus>
    with $Provider<SyncStatus> {
  /// Provides the current application synchronization status.
  ///
  /// Defaults to [SyncStatus.localOnly] until cloud sync is wired in Phase 7.
  SyncStatusProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStatusProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStatusHash();

  @$internal
  @override
  $ProviderElement<SyncStatus> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncStatus create(Ref ref) {
    return syncStatus(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncStatus value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncStatus>(value),
    );
  }
}

String _$syncStatusHash() => r'2cc56618c683beda5044d4ef1c4d2242a91e81a9';

/// Provides the local Drift [AppDatabase] on native mobile/desktop platforms.
///
/// Never invoked on Web builds (`kIsWeb`).

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

/// Provides the local Drift [AppDatabase] on native mobile/desktop platforms.
///
/// Never invoked on Web builds (`kIsWeb`).

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  /// Provides the local Drift [AppDatabase] on native mobile/desktop platforms.
  ///
  /// Never invoked on Web builds (`kIsWeb`).
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'e1db89b0af2fb9b76940149c570400a70a162941';

/// Provides the in-memory store used on unconfigured Web sessions before
/// Supabase repositories are enabled.

@ProviderFor(webSessionStore)
final webSessionStoreProvider = WebSessionStoreProvider._();

/// Provides the in-memory store used on unconfigured Web sessions before
/// Supabase repositories are enabled.

final class WebSessionStoreProvider
    extends
        $FunctionalProvider<
          InMemorySocoStore,
          InMemorySocoStore,
          InMemorySocoStore
        >
    with $Provider<InMemorySocoStore> {
  /// Provides the in-memory store used on unconfigured Web sessions before
  /// Supabase repositories are enabled.
  WebSessionStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'webSessionStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$webSessionStoreHash();

  @$internal
  @override
  $ProviderElement<InMemorySocoStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InMemorySocoStore create(Ref ref) {
    return webSessionStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InMemorySocoStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InMemorySocoStore>(value),
    );
  }
}

String _$webSessionStoreHash() => r'b652cbcbf02cb6a4849bd28c90e1f36db13b0ca9';

/// Provides the active platform [EquipmentRepository].

@ProviderFor(equipmentRepository)
final equipmentRepositoryProvider = EquipmentRepositoryProvider._();

/// Provides the active platform [EquipmentRepository].

final class EquipmentRepositoryProvider
    extends
        $FunctionalProvider<
          EquipmentRepository,
          EquipmentRepository,
          EquipmentRepository
        >
    with $Provider<EquipmentRepository> {
  /// Provides the active platform [EquipmentRepository].
  EquipmentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'equipmentRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$equipmentRepositoryHash();

  @$internal
  @override
  $ProviderElement<EquipmentRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  EquipmentRepository create(Ref ref) {
    return equipmentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EquipmentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EquipmentRepository>(value),
    );
  }
}

String _$equipmentRepositoryHash() =>
    r'8a4604f1b9f839d168189880d57844e14ba231b2';

/// Provides the active platform [BeanRepository].

@ProviderFor(beanRepository)
final beanRepositoryProvider = BeanRepositoryProvider._();

/// Provides the active platform [BeanRepository].

final class BeanRepositoryProvider
    extends $FunctionalProvider<BeanRepository, BeanRepository, BeanRepository>
    with $Provider<BeanRepository> {
  /// Provides the active platform [BeanRepository].
  BeanRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'beanRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$beanRepositoryHash();

  @$internal
  @override
  $ProviderElement<BeanRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  BeanRepository create(Ref ref) {
    return beanRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(BeanRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<BeanRepository>(value),
    );
  }
}

String _$beanRepositoryHash() => r'f5f6335cefb38e253c749354be32ef0a22cae87c';

/// Provides the active platform [RecipeRepository].

@ProviderFor(recipeRepository)
final recipeRepositoryProvider = RecipeRepositoryProvider._();

/// Provides the active platform [RecipeRepository].

final class RecipeRepositoryProvider
    extends
        $FunctionalProvider<
          RecipeRepository,
          RecipeRepository,
          RecipeRepository
        >
    with $Provider<RecipeRepository> {
  /// Provides the active platform [RecipeRepository].
  RecipeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeRepositoryHash();

  @$internal
  @override
  $ProviderElement<RecipeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RecipeRepository create(Ref ref) {
    return recipeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RecipeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RecipeRepository>(value),
    );
  }
}

String _$recipeRepositoryHash() => r'2b45db05552f7ba3709ecbdb7965185418a2aeb6';

/// Provides the active platform [ExportImportRepository].

@ProviderFor(exportImportRepository)
final exportImportRepositoryProvider = ExportImportRepositoryProvider._();

/// Provides the active platform [ExportImportRepository].

final class ExportImportRepositoryProvider
    extends
        $FunctionalProvider<
          ExportImportRepository,
          ExportImportRepository,
          ExportImportRepository
        >
    with $Provider<ExportImportRepository> {
  /// Provides the active platform [ExportImportRepository].
  ExportImportRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'exportImportRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$exportImportRepositoryHash();

  @$internal
  @override
  $ProviderElement<ExportImportRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ExportImportRepository create(Ref ref) {
    return exportImportRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ExportImportRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ExportImportRepository>(value),
    );
  }
}

String _$exportImportRepositoryHash() =>
    r'27c8b1d31d39f38d59e4dfa9b77c007fc5c65aee';
