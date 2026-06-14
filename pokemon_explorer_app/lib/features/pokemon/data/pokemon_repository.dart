import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../domain/pokemon_model.dart';

part 'pokemon_repository.g.dart';

class PokemonRepository {
  final Dio _dio;
  PokemonRepository(this._dio);

  Future<List<PokemonModel>> getPokemons({int page = 1, int limit = 24}) async {
    final response = await _dio.get('/pokemon', queryParameters: {
      'page': page,
      'limit': limit,
    });
    
    final List data = response.data['data'];
    return data.map((json) => PokemonModel.fromJson(json)).toList();
  }

  Future<PokemonModel> getPokemonDetail(int id) async {
    final response = await _dio.get('/pokemon/$id');
    return PokemonModel.fromJson(response.data['data']);
  }
  
}

@riverpod
PokemonRepository pokemonRepository(PokemonRepositoryRef ref) {
  return PokemonRepository(ref.watch(dioProvider));
}