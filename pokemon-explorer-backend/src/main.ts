import { createApp } from './infrastructure/http/app';
import { createServer } from 'http';
import { closeDatabaseConnection } from './infrastructure/database/client'; // 📍 เพิ่มบรรทัดนี้
import { logger } from './core/logger';

const PORT = process.env.PORT || 3000;

async function bootstrap() {
  const app = createApp();
  const server = createServer(app);

  // เริ่มเปิดรับ Request
  server.listen(PORT, () => {
    console.log(`🚀 Server is running on http://localhost:${PORT}`);
  });

  // --- Graceful Shutdown Logic ---
  // เมื่อรับคำสั่งปิด (เช่น กด Ctrl+C หรือ Docker สั่งปิด)
  const shutdown = async (signal: string) => {
    logger.info(`🛑 Received ${signal}. Closing server gracefully...`);
    
    server.close(async () => {
      logger.info('HTTP server closed.');
      
      // 📍 เรียกใช้ฟังก์ชันปิด Connection DB ที่เราสร้างขึ้นมาใหม่
      try {
        await closeDatabaseConnection();
      } catch (err) {
        logger.error({ err }, 'Error during DB connection closure');
      }

      logger.info('All resources released. Exiting process.');
      process.exit(0);
    });

    setTimeout(() => {
      logger.error('Forcing shutdown due to timeout');
      process.exit(1);
    }, 10000).unref();
  };

  process.on('SIGTERM', () => shutdown('SIGTERM'));
  process.on('SIGINT', () => shutdown('SIGINT'));
}

bootstrap().catch((err) => {
  console.error('Failed to start server:', err);
  process.exit(1);
});