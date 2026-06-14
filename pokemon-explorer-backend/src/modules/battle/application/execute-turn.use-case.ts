// src/modules/battle/application/execute-turn.use-case.ts
import { IBattleRepository } from '../domain/battle.repository.interface';
import { IPokemonRepository } from '../../pokemon/domain/pokemon.repository.interface';
import { NotFoundError, BadRequestError } from '../../../core/errors/app.error';

export class ExecuteTurnUseCase {
  constructor(
    private battleRepo: IBattleRepository,
    private pokemonRepo: IPokemonRepository
  ) {}

  async execute(userId: string, battleId: string, action: 'ATTACK' | 'FLEE') {
    const battle = await this.battleRepo.getBattleById(battleId);
    if (!battle || battle.userId !== userId) throw new NotFoundError('Battle not found');
    if (battle.status !== 'ONGOING') throw new BadRequestError('Battle is already over');

    // กรณีหนี
    if (action === 'FLEE') {
      await this.battleRepo.logEvent({ battleId, turnNumber: battle.currentTurn, description: 'You fled safely!' });
      return this.battleRepo.updateBattle(battleId, { status: 'FLED' });
    }

    // ดึงค่า Stats เพื่อมาคำนวณ Damage
    const playerPkmn = await this.pokemonRepo.getPokemonById(battle.playerPokemonId);
    const opponentPkmn = await this.pokemonRepo.getPokemonById(battle.opponentPokemonId);

    // --- PLAYER TURN ---
    // สูตรคำนวณ Damage อย่างง่าย: (Attack / Defense) * 10 * ตัวคูณสุ่ม
    const randomFactor = Math.random() * (1.2 - 0.8) + 0.8; // สุ่มแกว่ง 80% - 120%
    const playerDamage = Math.max(1, Math.floor((playerPkmn!.stats!.attack / opponentPkmn!.stats!.defense) * 10 * randomFactor));
    
    let newOpponentHp = Math.max(0, battle.opponentHp - playerDamage);
    
    await this.battleRepo.logEvent({ 
      battleId, turnNumber: battle.currentTurn, 
      description: `${playerPkmn!.name} attacked! Dealt ${playerDamage} damage.`, damageDealt: playerDamage 
    });

    // เช็คว่าศัตรูตายไหม
    if (newOpponentHp <= 0) {
      await this.battleRepo.logEvent({ battleId, turnNumber: battle.currentTurn, description: `${opponentPkmn!.name} fainted! You won!` });
      return this.battleRepo.updateBattle(battleId, { status: 'WON', opponentHp: 0 });
    }

    // --- OPPONENT TURN (สวนกลับอัตโนมัติ) ---
    const oppRandomFactor = Math.random() * (1.2 - 0.8) + 0.8;
    const oppDamage = Math.max(1, Math.floor((opponentPkmn!.stats!.attack / playerPkmn!.stats!.defense) * 10 * oppRandomFactor));
    
    let newPlayerHp = Math.max(0, battle.playerHp - oppDamage);

    await this.battleRepo.logEvent({ 
      battleId, turnNumber: battle.currentTurn, 
      description: `${opponentPkmn!.name} attacked back! Dealt ${oppDamage} damage.`, damageDealt: oppDamage 
    });

    if (newPlayerHp <= 0) {
      await this.battleRepo.logEvent({ battleId, turnNumber: battle.currentTurn, description: `${playerPkmn!.name} fainted! You lost...` });
      return this.battleRepo.updateBattle(battleId, { status: 'LOST', playerHp: 0, opponentHp: newOpponentHp });
    }

    // --- จบเทิร์น ---
    return this.battleRepo.updateBattle(battleId, {
      playerHp: newPlayerHp,
      opponentHp: newOpponentHp,
      currentTurn: battle.currentTurn + 1,
    });
  }
}