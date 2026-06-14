import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../domain/pokemon_model.dart';

part 'favorite_repository.g.dart';

class FavoriteRepository {
  final Dio _dio;
  FavoriteRepository(this._dio);

  Future<List<PokemonModel>> getFavorites() async {
    final response = await _dio.get('/favorites');
    final List data = response.data['data'] ?? [];
    return data.map((json) => PokemonModel.fromJson(json)).toList();
  }

  Future<void> addFavorite(int pokemonId) async {
    await _dio.post('/favorites', data: {'pokemonId': pokemonId.toString(),});
  }

  Future<void> removeFavorite(int pokemonId) async {
    await _dio.delete('/favorites/$pokemonId');
  }
}

@riverpod
FavoriteRepository favoriteRepository(FavoriteRepositoryRef ref) {
  return FavoriteRepository(ref.watch(dioProvider));
}