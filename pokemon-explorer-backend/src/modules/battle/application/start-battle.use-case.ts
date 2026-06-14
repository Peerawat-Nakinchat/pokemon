import { IBattleRepository } from '../domain/battle.repository.interface';
import { IPokemonRepository } from '../../pokemon/domain/pokemon.repository.interface'; // นำกลับมาใช้
import { BadRequestError } from '../../../core/errors/app.error';

export class StartBattleUseCase {
  constructor(
    private battleRepo: IBattleRepository,
    private pokemonRepo: IPokemonRepository 
  ) {}

  async execute(userId: string, playerTeam: number[]) {
    if (!playerTeam || playerTeam.length !== 3) {
      throw new BadRequestError('You must select exactly 3 Pokémon to enter the arena.');
    }

    const enemyTeamIds = Array.from({ length: 3 }, () => 
      Math.floor(Math.random() * 151) + 1
    );

    const enemyTeamDetails = await Promise.all(
      enemyTeamIds.map(async (id) => {
        const pokemon = await this.pokemonRepo.getPokemonById(id);
        return pokemon;
      })
    );

    const battle = await this.battleRepo.createBattle({
      userId,
      playerTeam,
      enemyTeam: enemyTeamIds,
      status: 'ONGOING',
    });

    return {
      battleId: battle.id,
      status: battle.status,
      playerTeam: battle.playerTeam,
      enemyTeam: enemyTeamDetails, // คืนค่าข้อมูลตัวเต็มไปให้ Flutter นำไปคำนวณและวาด UI ทันที
    };
  }
}