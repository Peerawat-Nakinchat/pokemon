// src/infrastructure/database/migrate.ts
import 'dotenv/config';
import { drizzle } from "drizzle-orm/postgres-js";
import { migrate } from "drizzle-orm/postgres-js/migrator";
import postgres from "postgres";
import { logger } from "../../core/logger";
import path from "path";

async function runMigration() {
  const databaseUrl = process.env.DATABASE_URL;

  logger.info("🚀 Starting Database Migration Process...");

  if (!databaseUrl) {
    logger.error("FATAL: DATABASE_URL environment variable is missing!");
    process.exit(1);
  }

  const migrationClient = postgres(databaseUrl, { max: 1 });
  const db = drizzle(migrationClient);

  try {
    await migrate(db, {
      migrationsFolder: path.join(process.cwd(), "drizzle"),
    });

    logger.info("🎉 Database Migration completed successfully!");
  } catch (error) {
    logger.error({ error }, "❌ Database Migration failed!");
    process.exit(1);
  } finally {
    // ปิด connection ทันทีหลังจากทำงานเสร็จ
    await migrationClient.end();
  }
}

// รันฟังก์ชัน
runMigration();
