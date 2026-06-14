// src/modules/favorites/infrastructure/favorite.repository.ts
import { eq, and } from 'drizzle-orm';
import { db } from '../../../infrastructure/database/client';
import { favorites } from '../../../infrastructure/database/schema';
import { IFavoriteRepository } from '../domain/favorite.repository.interface';
import { InternalServerError } from '../../../core/errors/app.error';

export class FavoriteRepository implements IFavoriteRepository {
  async add(userId: string, pokemonId: number): Promise<void> {
    try {
      await db.insert(favorites).values({ userId, pokemonId }).onConflictDoNothing();
    } catch (error) {
      throw new InternalServerError('Failed to add favorite');
    }
  }

  async remove(userId: string, pokemonId: number): Promise<void> {
    try {
      await db.delete(favorites).where(
        and(eq(favorites.userId, userId), eq(favorites.pokemonId, pokemonId))
      );
    } catch (error) {
      throw new InternalServerError('Failed to remove favorite');
    }
  }

  async checkExists(userId: string, pokemonId: number): Promise<boolean> {
    const result = await db.select().from(favorites).where(
      and(eq(favorites.userId, userId), eq(favorites.pokemonId, pokemonId))
    ).limit(1);
    
    return result.length > 0;
  }

  async getUserFavorites(userId: string): Promise<number[]> {
    const result = await db.select({ pokemonId: favorites.pokemonId })
      .from(favorites)
      .where(eq(favorites.userId, userId));
      
    return result.map(r => r.pokemonId);
  }
}