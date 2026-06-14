import { Router } from 'express';
import { BattleController } from './battle.controller';
import { BattleRepository } from '../infrastructure/battle.repository';
import { PokeApiRepository } from '../../pokemon/infrastructure/pokeapi.repository'; // นำกลับมา
import { StartBattleUseCase } from '../application/start-battle.use-case';
import { FinishBattleUseCase } from '../application/finish-battle.use-case';
import { requireAuth } from '../../../infrastructure/http/middlewares/auth.middleware';

const router = Router();

const battleRepo = new BattleRepository();
const pokeApiRepo = new PokeApiRepository();
const startUseCase = new StartBattleUseCase(battleRepo, pokeApiRepo);
const finishUseCase = new FinishBattleUseCase(battleRepo);
const controller = new BattleController(startUseCase, finishUseCase, battleRepo);

router.use(requireAuth);

router.post('/start', controller.start);
router.post('/:id/finish', controller.finish);
router.get('/:id', controller.getStatus);

export const battleRoutes = router;