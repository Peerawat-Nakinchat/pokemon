// src/infrastructure/database/client.ts
import 'dotenv/config';
import { drizzle } from 'drizzle-orm/postgres-js';
import postgres from 'postgres';
import * as schema from './schema';
import { logger } from '../../core/logger';

const databaseUrl = process.env.DATABASE_URL;

logger.info('🔌 Initializing Database Connection Pool...');

if (!databaseUrl) {
  logger.error('FATAL: DATABASE_URL environment variable is missing!');
  process.exit(1);
}

const queryClient = postgres(databaseUrl, {
  max: process.env.NODE_ENV === 'production' ? 20 : 5,
  idle_timeout: 30,
  connect_timeout: 10,
});

export const db = drizzle(queryClient, { schema });

/**
 * ฟังก์ชันสำหรับใช้ปิด Connection Pool ตอนที่เซิร์ฟเวอร์กำลังจะดับ (Graceful Shutdown)
 */
export async function closeDatabaseConnection() {
  logger.info('💤 Closing Database Connection Pool...');
  await queryClient.end();
  logger.info('✅ Database Connection Pool closed safely.');
}