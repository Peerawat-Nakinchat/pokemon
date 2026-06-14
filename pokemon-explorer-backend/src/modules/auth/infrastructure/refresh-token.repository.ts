// src/modules/auth/infrastructure/refresh-token.repository.ts
import { db } from '../../../infrastructure/database/client';
import { refreshTokens } from '../../../infrastructure/database/schema';

export class RefreshTokenRepository {
  async save(userId: string, tokenHash: string, expiresAt: Date): Promise<void> {
    await db.insert(refreshTokens).values({
      userId,
      tokenHash,
      expiresAt,
    });
  }
}