import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dio/dio.dart';
import 'package:pokemon_explorer_app/core/network/api_client.dart';
import '../../domain/pokemon_model.dart';

part 'evolution_provider.g.dart';

@riverpod
Future<List<PokemonModel>> pokemonEvolution(PokemonEvolutionRef ref, int pokemonId) async {
  final dio = ref.watch(dioProvider);
  
  final response = await dio.get('/pokemon/$pokemonId/evolution');
  final List data = response.data['data'] ?? [];
  
  return data.map((json) => PokemonModel.fromJson(json)).toList();
}