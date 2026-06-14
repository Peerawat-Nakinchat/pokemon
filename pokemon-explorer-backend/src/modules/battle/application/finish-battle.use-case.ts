import { IBattleRepository } from '../domain/battle.repository.interface';
import { NotFoundError, BadRequestError } from '../../../core/errors/app.error';

// โครงสร้าง Log เหตุการณ์ที่รับมาจาก Flutter
export interface BattleEventInput {
  turnNumber: number;
  description: string;
  damageDealt?: number | null;
}

export class FinishBattleUseCase {
  constructor(private battleRepo: IBattleRepository) {}

  async execute(
    userId: string, 
    battleId: string, 
    status: 'WON' | 'LOST' | 'FLED', 
    events: BattleEventInput[]
  ) {
    // 1. ตรวจสอบห้องต่อสู้
    const battle = await this.battleRepo.getBattleById(battleId);
    if (!battle || battle.userId !== userId) throw new NotFoundError('Battle not found');
    if (battle.status !== 'ONGOING') throw new BadRequestError('Battle is already over');

    // 2. อัปเดตสถานะผลลัพธ์สุดท้ายของแมตช์ลงตาราง battles
    const updatedBattle = await this.battleRepo.updateBattle(battleId, { 
      status,
      updatedAt: new Date()
    });

    // 3. บันทึกประวัติ Log การสู้รบทั้งหมดที่ส่งมาจาก Flutter เข้าตาราง battle_events แบบทีเดียว
    if (events && events.length > 0) {
      const eventsWithBattleId = events.map(event => ({
        battleId,
        turnNumber: event.turnNumber,
        description: event.description,
        damageDealt: event.damageDealt ?? null
      }));
      
      await this.battleRepo.logBulkEvents(eventsWithBattleId);
    }

    return updatedBattle;
  }
}