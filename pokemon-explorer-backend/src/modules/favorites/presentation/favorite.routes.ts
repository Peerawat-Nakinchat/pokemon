// src/modules/favorites/presentation/favorite.routes.ts
import { Router } from 'express';
import { FavoriteController } from './favorite.controller';
import { FavoriteRepository } from '../infrastructure/favorite.repository';
import { PokeApiRepository } from '../../pokemon/infrastructure/pokeapi.repository';
import { AddFavoriteUseCase } from '../application/add-favorite.use-case';
import { RemoveFavoriteUseCase } from '../application/remove-favorite.use-case';
import { GetFavoritesUseCase } from '../application/get-favorites.use-case';
import { requireAuth } from '../../../infrastructure/http/middlewares/auth.middleware'; // 📍 ยามเฝ้าประตู

const router = Router();

const favoriteRepo = new FavoriteRepository();
const pokeApiRepo = new PokeApiRepository(); // ใช้ Repository จากอีก Module

const addUseCase = new AddFavoriteUseCase(favoriteRepo);
const removeUseCase = new RemoveFavoriteUseCase(favoriteRepo);
const getUseCase = new GetFavoritesUseCase(favoriteRepo, pokeApiRepo);

const controller = new FavoriteController(addUseCase, removeUseCase, getUseCase);

// 📍 ทุก Route ในไฟล์นี้ต้องผ่าน Auth Middleware
router.use(requireAuth);

router.get('/', controller.getFavorites);
router.post('/', controller.addFavorite);
router.delete('/:pokemonId', controller.removeFavorite);

export const favoriteRoutes = router;