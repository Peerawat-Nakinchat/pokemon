// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$favoritePokemonHash() => r'a75448812f6a503187e3a4375797cdf3e4558198';

/// See also [FavoritePokemon].
@ProviderFor(FavoritePokemon)
final favoritePokemonProvider =
    AutoDisposeAsyncNotifierProvider<
      FavoritePokemon,
      List<PokemonModel>
    >.internal(
      FavoritePokemon.new,
      name: r'favoritePokemonProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$favoritePokemonHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$FavoritePokemon = AutoDisposeAsyncNotifier<List<PokemonModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
