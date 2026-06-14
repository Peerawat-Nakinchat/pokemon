// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'evolution_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$pokemonEvolutionHash() => r'afecdbd599b457db92b59eee97df3928ca8d39cf';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [pokemonEvolution].
@ProviderFor(pokemonEvolution)
const pokemonEvolutionProvider = PokemonEvolutionFamily();

/// See also [pokemonEvolution].
class PokemonEvolutionFamily extends Family<AsyncValue<List<PokemonModel>>> {
  /// See also [pokemonEvolution].
  const PokemonEvolutionFamily();

  /// See also [pokemonEvolution].
  PokemonEvolutionProvider call(int pokemonId) {
    return PokemonEvolutionProvider(pokemonId);
  }

  @override
  PokemonEvolutionProvider getProviderOverride(
    covariant PokemonEvolutionProvider provider,
  ) {
    return call(provider.pokemonId);
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'pokemonEvolutionProvider';
}

/// See also [pokemonEvolution].
class PokemonEvolutionProvider
    extends AutoDisposeFutureProvider<List<PokemonModel>> {
  /// See also [pokemonEvolution].
  PokemonEvolutionProvider(int pokemonId)
    : this._internal(
        (ref) => pokemonEvolution(ref as PokemonEvolutionRef, pokemonId),
        from: pokemonEvolutionProvider,
        name: r'pokemonEvolutionProvider',
        debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
            ? null
            : _$pokemonEvolutionHash,
        dependencies: PokemonEvolutionFamily._dependencies,
        allTransitiveDependencies:
            PokemonEvolutionFamily._allTransitiveDependencies,
        pokemonId: pokemonId,
      );

  PokemonEvolutionProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.pokemonId,
  }) : super.internal();

  final int pokemonId;

  @override
  Override overrideWith(
    FutureOr<List<PokemonModel>> Function(PokemonEvolutionRef provider) create,
  ) {
    return ProviderOverride(
      origin: this,
      override: PokemonEvolutionProvider._internal(
        (ref) => create(ref as PokemonEvolutionRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        pokemonId: pokemonId,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<PokemonModel>> createElement() {
    return _PokemonEvolutionProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is PokemonEvolutionProvider && other.pokemonId == pokemonId;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, pokemonId.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin PokemonEvolutionRef on AutoDisposeFutureProviderRef<List<PokemonModel>> {
  /// The parameter `pokemonId` of this provider.
  int get pokemonId;
}

class _PokemonEvolutionProviderElement
    extends AutoDisposeFutureProviderElement<List<PokemonModel>>
    with PokemonEvolutionRef {
  _PokemonEvolutionProviderElement(super.provider);

  @override
  int get pokemonId => (origin as PokemonEvolutionProvider).pokemonId;
}

// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
