// src/modules/auth/infrastructure/user.repository.ts
import { eq } from 'drizzle-orm';
import { db } from '../../../infrastructure/database/client';
import { users } from '../../../infrastructure/database/schema';
import { IUserRepository, User, CreateUserInput } from '../domain/user.repository.interface';

// คลาสนี้สืบทอด IUserRepository เป็นการรับประกันว่าจะมีฟังก์ชันครบตามที่ตกลงกันไว้
export class UserRepository implements IUserRepository {
  
  async findByEmail(email: string): Promise<User | null> {
    const result = await db.select().from(users).where(eq(users.email, email)).limit(1);
    return result[0] || null;
  }

  async findByUsername(username: string): Promise<User | null> {
    const result = await db.select().from(users).where(eq(users.username, username)).limit(1);
    return result[0] || null;
  }

  async create(data: CreateUserInput): Promise<User> {
    const result = await db.insert(users).values(data).returning();
    return result[0];
  }
}