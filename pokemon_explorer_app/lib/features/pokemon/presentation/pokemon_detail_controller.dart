import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../domain/pokemon_model.dart';
import '../data/pokemon_repository.dart';

part 'pokemon_detail_controller.g.dart';

@riverpod
Future<PokemonModel> pokemonDetail(PokemonDetailRef ref, int id) async {
  return ref.watch(pokemonRepositoryProvider).getPokemonDetail(id);
}