// src/modules/auth/domain/user.repository.interface.ts

import { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import { users } from '../../../infrastructure/database/schema';

export type User = InferSelectModel<typeof users>;
export type CreateUserInput = InferInsertModel<typeof users>;

export interface IUserRepository {
  findByEmail(email: string): Promise<User | null>;
  findByUsername(username: string): Promise<User | null>;
  create(data: CreateUserInput): Promise<User>;
}