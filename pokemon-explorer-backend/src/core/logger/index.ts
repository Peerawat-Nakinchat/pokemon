// src/core/logger/index.ts
import pino from 'pino';

const isDevelopment = process.env.NODE_ENV !== 'production';

export const logger = pino({
  level: process.env.LOG_LEVEL || 'info',
  // ในโหมด Development เราใช้ pino-pretty เพื่อให้คนอ่านง่าย (มีสีสัน)
  // แต่ใน Production เราจะใช้ format แบบ JSON ดิบๆ เพื่อให้เครื่องจักร (Log analyzer) อ่าน
  ...(isDevelopment && {
    transport: {
      target: 'pino-pretty',
      options: {
        colorize: true,
        translateTime: 'SYS:standard',
        ignore: 'pid,hostname', // ซ่อนข้อมูลที่เกะกะสายตาตอน dev
      },
    },
  }),
});