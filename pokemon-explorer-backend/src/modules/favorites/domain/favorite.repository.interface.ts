// src/modules/favorites/domain/favorite.repository.interface.ts

export interface IFavoriteRepository {
  add(userId: string, pokemonId: number): Promise<void>;
  remove(userId: string, pokemonId: number): Promise<void>;
  checkExists(userId: string, pokemonId: number): Promise<boolean>;
  getUserFavorites(userId: string): Promise<number[]>;
}