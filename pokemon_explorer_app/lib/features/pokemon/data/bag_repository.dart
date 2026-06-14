import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/network/api_client.dart';
import '../domain/pokemon_model.dart';

part 'bag_repository.g.dart';

class BagRepository {
  final Dio _dio;
  
  BagRepository(this._dio);
  
  Future<List<PokemonModel>> getMyPokemons() async {
    final response = await _dio.get('/collections'); 
    final List data = response.data['data'] ?? [];
    
    return data.map((json) {
      final Map<String, dynamic> pokemonData = json['pokemon'];
      return PokemonModel.fromJson(pokemonData);
    }).toList();
  }

  Future<void> catchPokemon(int pokemonId) async {
    await _dio.post('/collections', data: {
      'pokemonId': pokemonId,
    });
  }
}

@riverpod
BagRepository bagRepository(BagRepositoryRef ref) {
  return BagRepository(ref.watch(dioProvider));
}