// src/modules/favorites/application/remove-favorite.use-case.ts
import { IFavoriteRepository } from '../domain/favorite.repository.interface';

export class RemoveFavoriteUseCase {
  constructor(private favoriteRepository: IFavoriteRepository) {}

  async execute(userId: string, pokemonId: number) {
    await this.favoriteRepository.remove(userId, pokemonId);
  }
}