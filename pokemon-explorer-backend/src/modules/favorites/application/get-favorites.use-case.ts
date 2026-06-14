// src/modules/favorites/application/get-favorites.use-case.ts
import { IFavoriteRepository } from '../domain/favorite.repository.interface';
import { IPokemonRepository } from '../../pokemon/domain/pokemon.repository.interface';

export class GetFavoritesUseCase {
  constructor(
    private favoriteRepository: IFavoriteRepository,
    private pokemonRepository: IPokemonRepository 
  ) {}

  async execute(userId: string) {
    const pokemonIds = await this.favoriteRepository.getUserFavorites(userId);
    if (pokemonIds.length === 0) return [];
    const favoritePokemons = await Promise.all(
      pokemonIds.map(id => this.pokemonRepository.getPokemonById(id))
    );
    return favoritePokemons.filter(p => p !== null);
  }
}