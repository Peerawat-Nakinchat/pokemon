// src/modules/favorites/presentation/favorite.controller.ts
import { Request, Response, NextFunction } from 'express';
import { z } from 'zod';
import { AddFavoriteUseCase } from '../application/add-favorite.use-case';
import { RemoveFavoriteUseCase } from '../application/remove-favorite.use-case';
import { GetFavoritesUseCase } from '../application/get-favorites.use-case';

// Zod Validation
const pokemonIdParamSchema = z.object({
  pokemonId: z.string().transform((val) => parseInt(val, 10)).refine((val) => !isNaN(val) && val > 0, 'Invalid Pokemon ID')
});

export class FavoriteController {
  constructor(
    private addFavoriteUseCase: AddFavoriteUseCase,
    private removeFavoriteUseCase: RemoveFavoriteUseCase,
    private getFavoritesUseCase: GetFavoritesUseCase
  ) {}

  addFavorite = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { pokemonId } = pokemonIdParamSchema.parse(req.body); 
      const userId = req.user!.userId;

      await this.addFavoriteUseCase.execute(userId, pokemonId);
      res.status(201).json({ status: 'success', message: 'Added to favorites' });
    } catch (error) { next(error); }
  };

  removeFavorite = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { pokemonId } = pokemonIdParamSchema.parse(req.params);
      const userId = req.user!.userId;

      await this.removeFavoriteUseCase.execute(userId, pokemonId);
      res.status(200).json({ status: 'success', message: 'Removed from favorites' });
    } catch (error) { next(error); }
  };

  getFavorites = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const userId = req.user!.userId;
      const pokemons = await this.getFavoritesUseCase.execute(userId);
      res.status(200).json({ status: 'success', data: pokemons });
    } catch (error) { next(error); }
  };
}