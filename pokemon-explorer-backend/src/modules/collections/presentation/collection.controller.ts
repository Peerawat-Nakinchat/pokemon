// src/modules/collections/presentation/collection.controller.ts
import { Request, Response, NextFunction } from 'express';
import { z } from 'zod';
import { ManageCollectionUseCase } from '../application/manage-collection.use-case';
import { GetCollectionsUseCase } from '../application/get-collections.use-case';

const addSchema = z.object({
  body: z.object({
    pokemonId: z.number().positive(),
    nickname: z.string().max(50).optional(),
    notes: z.string().optional(),
  }),
});

const updateSchema = z.object({
  body: z.object({
    nickname: z.string().max(50).optional(),
    notes: z.string().optional(),
  }),
});

export class CollectionController {
  constructor(
    private manageUseCase: ManageCollectionUseCase,
    private getUseCase: GetCollectionsUseCase
  ) {}

  add = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const validated = addSchema.parse({ body: req.body });
      const result = await this.manageUseCase.addCapturedPokemon({
        ...validated.body,
        userId: req.user!.userId,
      });
      res.status(201).json({ status: 'success', data: result });
    } catch (error) { next(error); }
  };

  update = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params as { id: string };
      const validated = updateSchema.parse({ body: req.body });
      const result = await this.manageUseCase.updateCapturedPokemon(id, req.user!.userId, validated.body);
      res.status(200).json({ status: 'success', data: result });
    } catch (error) { next(error); }
  };

  delete = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { id } = req.params as { id: string };
      await this.manageUseCase.removeCapturedPokemon(id, req.user!.userId);
      res.status(200).json({ status: 'success', message: 'Pokemon released' });
    } catch (error) { next(error); }
  };

  getList = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const result = await this.getUseCase.getUserCollectionList(req.user!.userId);
      res.status(200).json({ status: 'success', data: result });
    } catch (error) { next(error); }
  };
}