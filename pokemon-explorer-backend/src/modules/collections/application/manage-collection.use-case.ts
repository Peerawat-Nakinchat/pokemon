// src/modules/collections/application/manage-collection.use-case.ts
import { ICollectionRepository } from '../domain/collection.repository.interface';
import { NotFoundError } from '../../../core/errors/app.error';

export interface AddCollectionDTO {
  userId: string;
  pokemonId: number;
  nickname?: string;
  notes?: string;
}

export class ManageCollectionUseCase {
  constructor(private collectionRepo: ICollectionRepository) {}

  async addCapturedPokemon(dto: AddCollectionDTO) {
    return this.collectionRepo.create(dto);
  }

  async updateCapturedPokemon(id: string, userId: string, data: { nickname?: string; notes?: string }) {
    const updated = await this.collectionRepo.update(id, userId, data);
    if (!updated) {
      throw new NotFoundError('Collection item not found or unauthorized');
    }
    return updated;
  }

  async removeCapturedPokemon(id: string, userId: string) {
    const deleted = await this.collectionRepo.delete(id, userId);
    if (!deleted) {
      throw new NotFoundError('Collection item not found or unauthorized');
    }
  }
}