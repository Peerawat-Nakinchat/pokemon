// src/modules/collections/domain/collection.repository.interface.ts
import { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import { collections } from '../../../infrastructure/database/schema';

export type CollectionItem = InferSelectModel<typeof collections>;
export type CreateCollectionInput = InferInsertModel<typeof collections>;

export interface ICollectionRepository {
  create(data: CreateCollectionInput): Promise<CollectionItem>;
  getUserCollections(userId: string): Promise<CollectionItem[]>;
  getById(id: string, userId: string): Promise<CollectionItem | null>;
  update(id: string, userId: string, data: Partial<CreateCollectionInput>): Promise<CollectionItem | null>;
  delete(id: string, userId: string): Promise<boolean>;
}