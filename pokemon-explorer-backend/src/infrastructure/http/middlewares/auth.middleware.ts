// src/infrastructure/http/middlewares/auth.middleware.ts
import { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';
import { UnauthorizedError } from '../../../core/errors/app.error';

declare global {
  namespace Express {
    interface Request {
      user?: { userId: string };
    }
  }
}

export const requireAuth = (req: Request, res: Response, next: NextFunction) => {
  try {
    const accessToken = req.cookies.accessToken;

    if (!accessToken) {
      throw new UnauthorizedError('Authentication required');
    }

    const decoded = jwt.verify(accessToken, process.env.JWT_ACCESS_SECRET!) as { userId: string };

    req.user = { userId: decoded.userId };
    
    next(); // ปล่อยผ่านให้ไปทำงานต่อ
  } catch (error) {
    next(new UnauthorizedError('Invalid or expired token'));
  }
};