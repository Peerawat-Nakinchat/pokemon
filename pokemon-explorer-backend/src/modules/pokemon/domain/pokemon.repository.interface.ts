import { PokemonEntity } from './pokemon.entity';

export interface IPokemonRepository {
  getPokemons(limit: number, offset: number): Promise<PokemonEntity[]>;
  getPokemonById(id: number): Promise<PokemonEntity | null>;
  getEvolutionChain(id: number): Promise<PokemonEntity[]>;
}