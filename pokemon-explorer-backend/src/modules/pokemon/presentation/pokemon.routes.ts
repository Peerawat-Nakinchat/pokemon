import { Router } from 'express';
import { PokemonController } from './pokemon.controller';
import { PokeApiRepository } from '../infrastructure/pokeapi.repository';
import { GetPokemonUseCase } from '../application/get-pokemon.use-case';

const router = Router();
const pokeApiRepository = new PokeApiRepository();
const getPokemonUseCase = new GetPokemonUseCase(pokeApiRepository);
const pokemonController = new PokemonController(getPokemonUseCase);

// API ค้นหาโปเกมอน ไม่จำเป็นต้องล็อกอิน (Public Routes)
router.get('/', pokemonController.getPokemons);
router.get('/:id', pokemonController.getPokemonById);
router.get('/:id/evolution', pokemonController.getEvolutionChain);
export const pokemonRoutes = router;