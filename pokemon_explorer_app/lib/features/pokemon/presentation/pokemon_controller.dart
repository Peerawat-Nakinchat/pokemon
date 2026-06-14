import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../domain/pokemon_model.dart';
import '../data/pokemon_repository.dart';
import 'package:flutter/foundation.dart';
part 'pokemon_controller.g.dart';

@riverpod
class PokemonListController extends _$PokemonListController {
  int _currentPage = 1;
  bool _isFetchingMore = false;
  bool _hasMore = true;

  @override
  FutureOr<List<PokemonModel>> build() async {
    _currentPage = 1;
    _hasMore = true;
    _isFetchingMore = false;
    
    return ref.read(pokemonRepositoryProvider).getPokemons(page: _currentPage, limit: 24);
  }

  Future<void> loadMore() async {
    if (_isFetchingMore || !_hasMore) return;

    _isFetchingMore = true;

    try {
      final nextPage = _currentPage + 1;
      final newPokemons = await ref.read(pokemonRepositoryProvider).getPokemons(page: nextPage, limit: 24);

      if (newPokemons.isEmpty) {
        _hasMore = false;
      } else {
        _currentPage = nextPage;
        
        final currentList = state.value ?? [];
        state = AsyncData([...currentList, ...newPokemons]); 
      }
    } catch (e) {
      debugPrint('Load more error: $e');
    } finally {
      _isFetchingMore = false;
    }
  }
}