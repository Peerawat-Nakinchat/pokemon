// src/modules/collections/application/get-collections.use-case.ts
import { ICollectionRepository } from '../domain/collection.repository.interface';
import { IPokemonRepository } from '../../pokemon/domain/pokemon.repository.interface';

export class GetCollectionsUseCase {
  constructor(
    private collectionRepo: ICollectionRepository,
    private pokemonRepo: IPokemonRepository
  ) {}

  async getUserCollectionList(userId: string) {
    // 1. ดึง Record จาก DB ของเรา (มี UUID, nickname, notes, pokemonId)
    const records = await this.collectionRepo.getUserCollections(userId);
    if (records.length === 0) return [];

    // 2. ดึงรายละเอียดจาก PokeAPI มาประกอบร่าง 
    // (ในอนาคตเราจะมา Refactor จุดนี้เพื่อป้องกันการยิง API รัวๆ ด้วยวิธี Chunking)
    const populatedCollections = await Promise.all(
      records.map(async (record) => {
        const pokemonDetail = await this.pokemonRepo.getPokemonById(record.pokemonId);
        return {
          id: record.id,
          nickname: record.nickname,
          notes: record.notes,
          capturedAt: record.capturedAt,
          pokemon: pokemonDetail // แนบ Object ของโปเกมอนไปด้วยเลย
        };
      })
    );

    return populatedCollections;
  }
}