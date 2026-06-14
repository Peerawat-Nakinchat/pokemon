import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/pokemon_model.dart';
import '../../data/bag_repository.dart';

part 'bag_provider.g.dart';

@riverpod
class MyBag extends _$MyBag {
  @override
  FutureOr<List<PokemonModel>> build() async {
    return ref.read(bagRepositoryProvider).getMyPokemons();
  }

  Future<bool> catchPokemon(PokemonModel pokemon) async {
    try {
      await ref.read(bagRepositoryProvider).catchPokemon(pokemon.id);
      final currentState = state.value ?? [];
      if (!currentState.any((p) => p.id == pokemon.id)) {
        state = AsyncData([...currentState, pokemon]);
      }
      return true;
    } catch (e) {
      print('Catch Error: $e');
      return false;
    }
  }
}