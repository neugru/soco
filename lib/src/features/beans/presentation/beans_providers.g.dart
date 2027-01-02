// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'beans_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches all non-deleted beans (optionally including archived items).

@ProviderFor(beansList)
final beansListProvider = BeansListFamily._();

/// Watches all non-deleted beans (optionally including archived items).

final class BeansListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Bean>>,
          List<Bean>,
          Stream<List<Bean>>
        >
    with $FutureModifier<List<Bean>>, $StreamProvider<List<Bean>> {
  /// Watches all non-deleted beans (optionally including archived items).
  BeansListProvider._({
    required BeansListFamily super.from,
    required bool super.argument,
  }) : super(
         retry: null,
         name: r'beansListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$beansListHash();

  @override
  String toString() {
    return r'beansListProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Bean>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<List<Bean>> create(Ref ref) {
    final argument = this.argument as bool;
    return beansList(ref, includeArchived: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BeansListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$beansListHash() => r'd9351843b34024d5ed284514e526613547685ea6';

/// Watches all non-deleted beans (optionally including archived items).

final class BeansListFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Bean>>, bool> {
  BeansListFamily._()
    : super(
        retry: null,
        name: r'beansListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches all non-deleted beans (optionally including archived items).

  BeansListProvider call({bool includeArchived = false}) =>
      BeansListProvider._(argument: includeArchived, from: this);

  @override
  String toString() => r'beansListProvider';
}

/// Watches a single non-deleted bean by [id].

@ProviderFor(beanDetail)
final beanDetailProvider = BeanDetailFamily._();

/// Watches a single non-deleted bean by [id].

final class BeanDetailProvider
    extends $FunctionalProvider<AsyncValue<Bean?>, Bean?, Stream<Bean?>>
    with $FutureModifier<Bean?>, $StreamProvider<Bean?> {
  /// Watches a single non-deleted bean by [id].
  BeanDetailProvider._({
    required BeanDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'beanDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$beanDetailHash();

  @override
  String toString() {
    return r'beanDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Bean?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Bean?> create(Ref ref) {
    final argument = this.argument as String;
    return beanDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is BeanDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$beanDetailHash() => r'633fb4041fa2da9df3f69a5f721cfc54ab9ba31a';

/// Watches a single non-deleted bean by [id].

final class BeanDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Bean?>, String> {
  BeanDetailFamily._()
    : super(
        retry: null,
        name: r'beanDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches a single non-deleted bean by [id].

  BeanDetailProvider call(String id) =>
      BeanDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'beanDetailProvider';
}

/// Watches recipes linked to bean [beanId].

@ProviderFor(recipesForBean)
final recipesForBeanProvider = RecipesForBeanFamily._();

/// Watches recipes linked to bean [beanId].

final class RecipesForBeanProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Recipe>>,
          List<Recipe>,
          Stream<List<Recipe>>
        >
    with $FutureModifier<List<Recipe>>, $StreamProvider<List<Recipe>> {
  /// Watches recipes linked to bean [beanId].
  RecipesForBeanProvider._({
    required RecipesForBeanFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipesForBeanProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipesForBeanHash();

  @override
  String toString() {
    return r'recipesForBeanProvider'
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
    return recipesForBean(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipesForBeanProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipesForBeanHash() => r'07b695d0ba0338550425af8611028fdf58d2de4d';

/// Watches recipes linked to bean [beanId].

final class RecipesForBeanFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Recipe>>, String> {
  RecipesForBeanFamily._()
    : super(
        retry: null,
        name: r'recipesForBeanProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches recipes linked to bean [beanId].

  RecipesForBeanProvider call(String beanId) =>
      RecipesForBeanProvider._(argument: beanId, from: this);

  @override
  String toString() => r'recipesForBeanProvider';
}

/// Controls and persists whether bean list cards render extended metadata.

@ProviderFor(BeansCardDetailedController)
final beansCardDetailedControllerProvider =
    BeansCardDetailedControllerProvider._();

/// Controls and persists whether bean list cards render extended metadata.
final class BeansCardDetailedControllerProvider
    extends $NotifierProvider<BeansCardDetailedController, bool> {
  /// Controls and persists whether bean list cards render extended metadata.
  BeansCardDetailedControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'beansCardDetailedControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$beansCardDetailedControllerHash();

  @$internal
  @override
  BeansCardDetailedController create() => BeansCardDetailedController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$beansCardDetailedControllerHash() =>
    r'815f5b3f70b6241be917da16519336f8425e7556';

/// Controls and persists whether bean list cards render extended metadata.

abstract class _$BeansCardDetailedController extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
