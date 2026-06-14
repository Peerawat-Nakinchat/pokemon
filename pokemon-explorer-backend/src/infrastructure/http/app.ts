import express, { Application, Request, Response, NextFunction } from "express";
import cors from "cors";
import helmet from "helmet";
import compression from "compression";
import { AppError, NotFoundError } from "../../core/errors/app.error";
import { logger } from "../../core/logger";
import cookieParser from "cookie-parser";

// All Routes และ Controllers ของแต่ละ Module
import { authRoutes } from "../../modules/auth/presentation/auth.routes";
import { pokemonRoutes } from "../../modules/pokemon/presentation/pokemon.routes";
import { favoriteRoutes } from "../../modules/favorites/presentation/favorite.routes";
import { collectionRoutes } from "../../modules/collections/presentation/collection.routes";
import { battleRoutes } from "../../modules/battle/presentation/battle.routes";

export function createApp(): Application {
  const app = express();

  app.use(helmet()); // ป้องกันช่องโหว่ HTTP Headers พื้นฐาน
  app.use(
    cors({
      origin: true, // ใน Production ต้องระบุ URL ของ Frontend จริงๆ
      credentials: true,
    }),
  );
  app.use(cookieParser());
  app.use(compression()); // บีบอัด Response Body ให้เล็กลง (ลด Bandwidth)
  app.use(express.json({ limit: "1mb" })); // รับ JSON Payload และจำกัดขนาดป้องกัน DoS Attack
  app.use(express.urlencoded({ extended: true }));

  app.get("/health", (req: Request, res: Response) => {
    res.status(200).json({ status: "OK", timestamp: new Date().toISOString() });
  });

  // --- Routes ---
  app.use("/api/v1/auth", authRoutes);
  app.use('/api/v1/pokemon', pokemonRoutes);
  app.use('/api/v1/favorites', favoriteRoutes);
  app.use('/api/v1/collections', collectionRoutes);
  app.use('/api/v1/battles', battleRoutes);

  app.use((req: Request, res: Response, next: NextFunction) => {
    next(new NotFoundError(`Route ${req.method} ${req.originalUrl} not found`));
  });

  app.use((err: Error, req: Request, res: Response, next: NextFunction) => {
    // ถ้าเป็น Error ที่เราสร้างเอง (AppError)
    if (err instanceof AppError) {
      if (!err.isOperational) {
        logger.error(
          { err },
          "🚨 [System Error]: An unexpected error occurred",
        );
      } else {
        logger.warn(`⚠️ [Operational Error]: ${err.message}`);
      }

      return res.status(err.statusCode).json({
        status: "error",
        message: err.message,
      });
    }

    logger.fatal({ err }, "🔥 [Unhandled Exception]: Critical failure");

    return res.status(500).json({
      status: "error",
      message:
        process.env.NODE_ENV === "production"
          ? "Something went wrong on our end."
          : err.message,
    });
  });

  return app;
}
