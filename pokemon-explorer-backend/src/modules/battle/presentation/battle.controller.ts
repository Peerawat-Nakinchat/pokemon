import { Request, Response, NextFunction } from 'express';
import { z } from 'zod';
import { StartBattleUseCase } from '../application/start-battle.use-case';
import { FinishBattleUseCase } from '../application/finish-battle.use-case'; // เปลี่ยนชื่อ Import
import { BattleRepository } from '../infrastructure/battle.repository';

// Schema สำหรับเริ่มเกม: บังคับให้ส่ง playerTeam เป็น Array 3 ตัว
const startSchema = z.object({
  body: z.object({
    playerTeam: z.array(z.number().positive()).length(3, 'Team must have exactly 3 Pokémon'),
  }),
});

// Schema สำหรับจบเกม: รับ status และ logs การต่อสู้ทั้งหมดจาก Flutter
const finishSchema = z.object({
  body: z.object({
    status: z.enum(['WON', 'LOST', 'FLED']),
    events: z.array(
      z.object({
        turnNumber: z.number().int().positive(),
        description: z.string(),
        damageDealt: z.number().optional().nullable(),
      })
    ),
  }),
});

export class BattleController {
  constructor(
    private startBattleUseCase: StartBattleUseCase,
    private finishBattleUseCase: FinishBattleUseCase, // อัปเดต Constructor
    private battleRepo: BattleRepository 
  ) {}

  start = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const validated = startSchema.parse({ body: req.body });
      // ส่ง Array 3 ตัวไปให้ Use Case
      const result = await this.startBattleUseCase.execute(req.user!.userId, validated.body.playerTeam);
      res.status(201).json({ status: 'success', data: result });
    } catch (error) { next(error); }
  };

  // เปลี่ยนชื่อจาก executeTurn เป็น finish
  finish = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const battleId = req.params.id as string;
      const validated = finishSchema.parse({ body: req.body });
      // ส่งค่าทั้งหมดไปให้ Finish Use Case จัดการ Bulk Insert
      const result = await this.finishBattleUseCase.execute(
        req.user!.userId, 
        battleId, 
        validated.body.status, 
        validated.body.events
      );
      res.status(200).json({ status: 'success', data: result });
    } catch (error) { next(error); }
  };

  getStatus = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const battleId = req.params.id as string;
      const battle = await this.battleRepo.getBattleById(battleId);
      const events = await this.battleRepo.getEventsByBattleId(battleId);
      
      if (!battle || battle.userId !== req.user!.userId) {
        return res.status(404).json({ status: 'error', message: 'Battle not found' });
      }
      
      res.status(200).json({ status: 'success', data: { battle, logs: events } });
    } catch (error) { next(error); }
  };
}