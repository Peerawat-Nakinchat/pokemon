// src/modules/battle/domain/battle.repository.interface.ts
import { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import { battles, battleEvents } from '../../../infrastructure/database/schema';

export type Battle = InferSelectModel<typeof battles>;
export type BattleEvent = InferSelectModel<typeof battleEvents>;

export interface IBattleRepository {
  createBattle(data: InferInsertModel<typeof battles>): Promise<Battle>;
  getBattleById(id: string): Promise<Battle | null>;
  updateBattle(id: string, data: Partial<InferInsertModel<typeof battles>>): Promise<Battle>;
  logEvent(data: InferInsertModel<typeof battleEvents>): Promise<void>;
  getEventsByBattleId(battleId: string): Promise<BattleEvent[]>;
  logBulkEvents(events: any[]): Promise<void>;
}