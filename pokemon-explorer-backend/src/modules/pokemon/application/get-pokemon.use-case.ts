import { IPokemonRepository } from '../domain/pokemon.repository.interface';
import { NotFoundError } from '../../../core/errors/app.error';

export class GetPokemonUseCase {
  constructor(private pokemonRepository: IPokemonRepository) {}

  async getList(page: number, limit: number = 24) {
    const offset = (page - 1) * limit;
    return this.pokemonRepository.getPokemons(limit, offset);
  }

  async getDetail(id: number) {
    const pokemon = await this.pokemonRepository.getPokemonById(id);
    if (!pokemon) throw new NotFoundError(`Pokemon ID ${id} not found`);
    return pokemon;
  }

  async getEvolution(id: number) {
    const pokemonExists = await this.pokemonRepository.getPokemonById(id);
    if (!pokemonExists) throw new NotFoundError(`Pokemon ID ${id} not found`);

    return this.pokemonRepository.getEvolutionChain(id);
  }
}