// src/modules/collections/presentation/collection.routes.ts
import { Router } from 'express';
import { CollectionController } from './collection.controller';
import { CollectionRepository } from '../infrastructure/collection.repository';
import { PokeApiRepository } from '../../pokemon/infrastructure/pokeapi.repository';
import { ManageCollectionUseCase } from '../application/manage-collection.use-case';
import { GetCollectionsUseCase } from '../application/get-collections.use-case';
import { requireAuth } from '../../../infrastructure/http/middlewares/auth.middleware';

const router = Router();

const collectionRepo = new CollectionRepository();
const pokeApiRepo = new PokeApiRepository();

const manageUseCase = new ManageCollectionUseCase(collectionRepo);
const getUseCase = new GetCollectionsUseCase(collectionRepo, pokeApiRepo);

const controller = new CollectionController(manageUseCase, getUseCase);

router.use(requireAuth); // 📍 บังคับล็อกอิน

router.get('/', controller.getList);
router.post('/', controller.add);
router.patch('/:id', controller.update);
router.delete('/:id', controller.delete);

export const collectionRoutes = router;