import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/pokemon_model.dart';
import '../../data/favorite_repository.dart';

part 'favorite_provider.g.dart';

@riverpod
class FavoritePokemon extends _$FavoritePokemon {
  @override
  FutureOr<List<PokemonModel>> build() async {
    return ref.read(favoriteRepositoryProvider).getFavorites();
  }

  Future<void> toggle(PokemonModel pokemon) async {
    final previousState = state.value ?? [];
    final isCurrentlyFavorite = previousState.any((p) => p.id == pokemon.id);
    if (isCurrentlyFavorite) {
      state = AsyncData(previousState.where((p) => p.id != pokemon.id).toList());
    } else {
      state = AsyncData([...previousState, pokemon]);
    }
    try {
      if (isCurrentlyFavorite) {
        await ref.read(favoriteRepositoryProvider).removeFavorite(pokemon.id);
      } else {
        await ref.read(favoriteRepositoryProvider).addFavorite(pokemon.id);
      }
    } catch (e) {
      print('Favorite API Error: $e');
      state = AsyncData(previousState); 
    }
  }
}