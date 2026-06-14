import { Request, Response, NextFunction } from 'express';
import { GetPokemonUseCase } from '../application/get-pokemon.use-case';

export class PokemonController {
  constructor(private getPokemonUseCase: GetPokemonUseCase) {}

  getPokemons = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const page = parseInt(req.query.page as string) || 1;
      const limit = parseInt(req.query.limit as string) || 24;

      const pokemons = await this.getPokemonUseCase.getList(page, limit);
      res.status(200).json({ status: 'success', data: pokemons });
    } catch (error) { next(error); }
  };

  getPokemonById = async (req: Request, res: Response, next: NextFunction) => {
    
    try {
      const id = parseInt(req.params.id as string);
      if (isNaN(id)) return res.status(400).json({ status: 'error', message: 'Invalid ID' });

      const pokemon = await this.getPokemonUseCase.getDetail(id);
      res.status(200).json({ status: 'success', data: pokemon });
    } catch (error) { next(error); }
  };

  getEvolutionChain = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const id = parseInt(req.params.id as string);
      if (isNaN(id)) {
        return res.status(400).json({ status: 'error', message: 'Invalid Pokemon ID' });
      }

      const evolutions = await this.getPokemonUseCase.getEvolution(id);
      
      res.status(200).json({
        status: 'success',
        data: evolutions, // คืนค่าเป็น Array ออกไปให้ Flutter
      });
    } catch (error) {
      next(error); 
    }
  };
}