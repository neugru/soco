// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'equipment_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches all non-deleted equipment items alongside their active settings.

@ProviderFor(equipmentListWithSettings)
final equipmentListWithSettingsProvider = EquipmentListWithSettingsFamily._();

/// Watches all non-deleted equipment items alongside their active settings.

final class EquipmentListWithSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<EquipmentWithSettings>>,
          List<EquipmentWithSettings>,
          Stream<List<EquipmentWithSettings>>
        >
    with
        $FutureModifier<List<EquipmentWithSettings>>,
        $StreamProvider<List<EquipmentWithSettings>> {
  /// Watches all non-deleted equipment items alongside their active settings.
  EquipmentListWithSettingsProvider._({
    required EquipmentListWithSettingsFamily super.from,
    required bool super.argument,
  }) : super(
         retry: null,
         name: r'equipmentListWithSettingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$equipmentListWithSettingsHash();

  @override
  String toString() {
    return r'equipmentListWithSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<EquipmentWithSettings>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<EquipmentWithSettings>> create(Ref ref) {
    final argument = this.argument as bool;
    return equipmentListWithSettings(ref, includeArchived: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EquipmentListWithSettingsProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$equipmentListWithSettingsHash() =>
    r'b586e36ef70368d8058cdfc5d099c17ec391071d';

/// Watches all non-deleted equipment items alongside their active settings.

final class EquipmentListWithSettingsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<EquipmentWithSettings>>, bool> {
  EquipmentListWithSettingsFamily._()
    : super(
        retry: null,
        name: r'equipmentListWithSettingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches all non-deleted equipment items alongside their active settings.

  EquipmentListWithSettingsProvider call({bool includeArchived = false}) =>
      EquipmentListWithSettingsProvider._(
        argument: includeArchived,
        from: this,
      );

  @override
  String toString() => r'equipmentListWithSettingsProvider';
}

/// Watches a single equipment item along with its ordered custom settings.

@ProviderFor(equipmentDetail)
final equipmentDetailProvider = EquipmentDetailFamily._();

/// Watches a single equipment item along with its ordered custom settings.

final class EquipmentDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<EquipmentWithSettings?>,
          EquipmentWithSettings?,
          Stream<EquipmentWithSettings?>
        >
    with
        $FutureModifier<EquipmentWithSettings?>,
        $StreamProvider<EquipmentWithSettings?> {
  /// Watches a single equipment item along with its ordered custom settings.
  EquipmentDetailProvider._({
    required EquipmentDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'equipmentDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$equipmentDetailHash();

  @override
  String toString() {
    return r'equipmentDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<EquipmentWithSettings?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<EquipmentWithSettings?> create(Ref ref) {
    final argument = this.argument as String;
    return equipmentDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EquipmentDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$equipmentDetailHash() => r'cdb4b75a7eeb16f1d753815cba28dfa5e970f3f4';

/// Watches a single equipment item along with its ordered custom settings.

final class EquipmentDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<EquipmentWithSettings?>, String> {
  EquipmentDetailFamily._()
    : super(
        retry: null,
        name: r'equipmentDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches a single equipment item along with its ordered custom settings.

  EquipmentDetailProvider call(String id) =>
      EquipmentDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'equipmentDetailProvider';
}

/// Watches recipes currently referencing equipment [equipmentId].

@ProviderFor(recipesForEquipment)
final recipesForEquipmentProvider = RecipesForEquipmentFamily._();

/// Watches recipes currently referencing equipment [equipmentId].

final class RecipesForEquipmentProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Recipe>>,
          List<Recipe>,
          Stream<List<Recipe>>
        >
    with $FutureModifier<List<Recipe>>, $StreamProvider<List<Recipe>> {
  /// Watches recipes currently referencing equipment [equipmentId].
  RecipesForEquipmentProvider._({
    required RecipesForEquipmentFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipesForEquipmentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipesForEquipmentHash();

  @override
  String toString() {
    return r'recipesForEquipmentProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Recipe>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Recipe>> create(Ref ref) {
    final argument = this.argument as String;
    return recipesForEquipment(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipesForEquipmentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipesForEquipmentHash() =>
    r'7f8dca41767ef3232174d21084b9dcdbe52fd4c6';

/// Watches recipes currently referencing equipment [equipmentId].

final class RecipesForEquipmentFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Recipe>>, String> {
  RecipesForEquipmentFamily._()
    : super(
        retry: null,
        name: r'recipesForEquipmentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches recipes currently referencing equipment [equipmentId].

  RecipesForEquipmentProvider call(String equipmentId) =>
      RecipesForEquipmentProvider._(argument: equipmentId, from: this);

  @override
  String toString() => r'recipesForEquipmentProvider';
}
