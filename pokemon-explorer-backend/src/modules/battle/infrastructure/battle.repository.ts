// src/modules/battle/infrastructure/battle.repository.ts
import { eq } from 'drizzle-orm';
import { db } from '../../../infrastructure/database/client';
import { battles, battleEvents } from '../../../infrastructure/database/schema';
import { IBattleRepository, Battle, BattleEvent } from '../domain/battle.repository.interface';

export class BattleRepository implements IBattleRepository {
  async createBattle(data: any): Promise<Battle> {
    const result = await db.insert(battles).values(data).returning();
    return result[0];
  }

  async getBattleById(id: string): Promise<Battle | null> {
    const result = await db.select().from(battles).where(eq(battles.id, id)).limit(1);
    return result[0] || null;
  }

  async updateBattle(id: string, data: any): Promise<Battle> {
    const result = await db.update(battles).set(data).where(eq(battles.id, id)).returning();
    return result[0];
  }

  async logEvent(data: any): Promise<void> {
    await db.insert(battleEvents).values(data);
  }

  async getEventsByBattleId(battleId: string): Promise<BattleEvent[]> {
    return db.select().from(battleEvents).where(eq(battleEvents.battleId, battleId)).orderBy(battleEvents.createdAt);
  }

  async logBulkEvents(events: any[]): Promise<void> {
    // ป้องกันกรณีส่ง Array ว่างมา
    if (!events || events.length === 0) {
      return; 
    }
    
    // ใช้ Drizzle ทำ Bulk Insert บันทึกประวัติทั้งหมดใน 1 Transaction
    await db.insert(battleEvents).values(events);
  }
}