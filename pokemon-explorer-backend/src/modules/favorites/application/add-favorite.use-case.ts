// src/modules/favorites/application/add-favorite.use-case.ts
import { IFavoriteRepository } from '../domain/favorite.repository.interface';
import { BadRequestError } from '../../../core/errors/app.error';

export class AddFavoriteUseCase {
  constructor(private favoriteRepository: IFavoriteRepository) {}

  async execute(userId: string, pokemonId: number) {
    const exists = await this.favoriteRepository.checkExists(userId, pokemonId);
    if (exists) {
      throw new BadRequestError('Pokemon is already in favorites');
    }
    await this.favoriteRepository.add(userId, pokemonId);
  }
}