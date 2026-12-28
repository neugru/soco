// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipes_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Watches all non-deleted recipes hydrated with bean and equipment metadata.

@ProviderFor(recipeDetailsList)
final recipeDetailsListProvider = RecipeDetailsListProvider._();

/// Watches all non-deleted recipes hydrated with bean and equipment metadata.

final class RecipeDetailsListProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RecipeDetail>>,
          List<RecipeDetail>,
          Stream<List<RecipeDetail>>
        >
    with
        $FutureModifier<List<RecipeDetail>>,
        $StreamProvider<List<RecipeDetail>> {
  /// Watches all non-deleted recipes hydrated with bean and equipment metadata.
  RecipeDetailsListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'recipeDetailsListProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$recipeDetailsListHash();

  @$internal
  @override
  $StreamProviderElement<List<RecipeDetail>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RecipeDetail>> create(Ref ref) {
    return recipeDetailsList(ref);
  }
}

String _$recipeDetailsListHash() => r'0f9a623b6a181d0f002cde974f4e8b143a1fffdb';

/// Watches the full [RecipeDetail] aggregate for recipe [id].

@ProviderFor(recipeDetail)
final recipeDetailProvider = RecipeDetailFamily._();

/// Watches the full [RecipeDetail] aggregate for recipe [id].

final class RecipeDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<RecipeDetail?>,
          RecipeDetail?,
          Stream<RecipeDetail?>
        >
    with $FutureModifier<RecipeDetail?>, $StreamProvider<RecipeDetail?> {
  /// Watches the full [RecipeDetail] aggregate for recipe [id].
  RecipeDetailProvider._({
    required RecipeDetailFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recipeDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipeDetailHash();

  @override
  String toString() {
    return r'recipeDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<RecipeDetail?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<RecipeDetail?> create(Ref ref) {
    final argument = this.argument as String;
    return recipeDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecipeDetailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipeDetailHash() => r'8560ea5325b631d421a9259fb821763f3c124aa1';

/// Watches the full [RecipeDetail] aggregate for recipe [id].

final class RecipeDetailFamily extends $Family
    with $FunctionalFamilyOverride<Stream<RecipeDetail?>, String> {
  RecipeDetailFamily._()
    : super(
        retry: null,
        name: r'recipeDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Watches the full [RecipeDetail] aggregate for recipe [id].

  RecipeDetailProvider call(String id) =>
      RecipeDetailProvider._(argument: id, from: this);

  @override
  String toString() => r'recipeDetailProvider';
}
