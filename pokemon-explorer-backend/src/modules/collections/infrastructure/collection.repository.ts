// src/modules/collections/infrastructure/collection.repository.ts
import { eq, and } from 'drizzle-orm';
import { db } from '../../../infrastructure/database/client';
import { collections } from '../../../infrastructure/database/schema';
import { ICollectionRepository, CollectionItem, CreateCollectionInput } from '../domain/collection.repository.interface';

export class CollectionRepository implements ICollectionRepository {
  async create(data: CreateCollectionInput): Promise<CollectionItem> {
    const result = await db.insert(collections).values(data).returning();
    return result[0];
  }

  async getUserCollections(userId: string): Promise<CollectionItem[]> {
    return db.select().from(collections).where(eq(collections.userId, userId));
  }

  async getById(id: string, userId: string): Promise<CollectionItem | null> {
    const result = await db.select()
      .from(collections)
      .where(and(eq(collections.id, id), eq(collections.userId, userId)))
      .limit(1);
    return result[0] || null;
  }

  async update(id: string, userId: string, data: Partial<CreateCollectionInput>): Promise<CollectionItem | null> {
    const result = await db.update(collections)
      .set({ ...data, capturedAt: data.capturedAt ? new Date(data.capturedAt) : undefined })
      .where(and(eq(collections.id, id), eq(collections.userId, userId)))
      .returning();
    return result[0] || null;
  }

  async delete(id: string, userId: string): Promise<boolean> {
    const result = await db.delete(collections)
      .where(and(eq(collections.id, id), eq(collections.userId, userId)))
      .returning();
    return result.length > 0;
  }
}