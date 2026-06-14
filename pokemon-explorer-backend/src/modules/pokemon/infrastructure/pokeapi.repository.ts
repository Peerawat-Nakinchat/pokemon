import axios from 'axios';
import { IPokemonRepository } from '../domain/pokemon.repository.interface';
import { PokemonEntity } from '../domain/pokemon.entity';
import { logger } from '../../../core/logger';
import { InternalServerError } from '../../../core/errors/app.error';

export class PokeApiRepository implements IPokemonRepository {
  private readonly baseUrl = 'https://pokeapi.co/api/v2';
  private typesCache = new Map<number, string[]>();

  async getPokemons(limit: number, offset: number): Promise<PokemonEntity[]> {
    try {
      const response = await axios.get(`${this.baseUrl}/pokemon?limit=${limit}&offset=${offset}`);
      
      const pokemons = await Promise.all(
        response.data.results.map(async (p: any) => {
          const id = parseInt(p.url.split('/').filter(Boolean).pop());
          
          let types: string[] = [];
          if (this.typesCache.has(id)) {
            types = this.typesCache.get(id)!;
          } else {
            try {
              const detailResponse = await axios.get(p.url);
              types = detailResponse.data.types.map((t: any) => t.type.name);
              this.typesCache.set(id, types);
            } catch (err) {
              logger.warn(`Failed to fetch types for Pokemon ID: ${id}`);
              types = []; // กันเหนียวกรณีพัง
            }
          }
          
          return {
            id,
            name: p.name,
            types: types,
            imageUrl: `https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/${id}.png`,
          };
        })
      );

      return pokemons;
    } catch (error) {
      logger.error({ error }, 'Failed to fetch pokemons');
      throw new InternalServerError('External API error');
    }
  }

  async getPokemonById(id: number): Promise<PokemonEntity | null> {
    try {
      const response = await axios.get(`${this.baseUrl}/pokemon/${id}`);
      const data = response.data;

      return {
        id: data.id,
        name: data.name,
        types: data.types.map((t: any) => t.type.name),
        imageUrl: data.sprites.other['official-artwork'].front_default || data.sprites.front_default,
        weight: data.weight,
        height: data.height,
        stats: {
          hp: data.stats.find((s: any) => s.stat.name === 'hp')?.base_stat || 0,
          attack: data.stats.find((s: any) => s.stat.name === 'attack')?.base_stat || 0,
          defense: data.stats.find((s: any) => s.stat.name === 'defense')?.base_stat || 0,
          speed: data.stats.find((s: any) => s.stat.name === 'speed')?.base_stat || 0,
        }
      };
    } catch (error: any) {
      if (error.response?.status === 404) return null;
      logger.error({ error }, 'Failed to fetch pokemon details');
      throw new InternalServerError('Error fetching pokemon details');
    }
  }

  async getEvolutionChain(id: number): Promise<any[]> {
    try {
      const speciesResponse = await axios.get(`${this.baseUrl}/pokemon-species/${id}`);
      const chainUrl = speciesResponse.data.evolution_chain.url;
      const chainResponse = await axios.get(chainUrl);
      let chainData = chainResponse.data.chain;

      const evolutionList: any[] = [];

      while (chainData) {
        const currentId = parseInt(chainData.species.url.split('/').filter(Boolean).pop());
        
        evolutionList.push({
          id: currentId,
          name: chainData.species.name,
          imageUrl: `https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/${currentId}.png`,
        });

        chainData = chainData.evolves_to[0];
      }

      return evolutionList;
    } catch (error) {
      logger.error({ error }, `Failed to fetch evolution chain for id: ${id}`);
      throw new InternalServerError('Error fetching evolution chain');
    }
  }
}