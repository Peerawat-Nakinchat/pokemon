// src/core/errors/app.error.ts

/**
 * Base Error Class สำหรับระบบของเรา
 * Error ทุกตัวในแอปพลิเคชันต้องสืบทอด (Extend) มาจากคลาสนี้
 */
export class AppError extends Error {
  public readonly statusCode: number;
  public readonly isOperational: boolean;

  constructor(message: string, statusCode: number, isOperational = true) {
    super(message);
    Object.setPrototypeOf(this, new.target.prototype); // คืนค่า Prototype chain ให้ถูกต้องเมื่อถูก Extend
    
    this.statusCode = statusCode;
    this.isOperational = isOperational; // true = คาดการณ์ไว้แล้ว (เช่น user กรอกฟอร์มผิด), false = บั๊กของระบบ/ยิง DB ไม่ติด
    
    Error.captureStackTrace(this, this.constructor);
  }
}

// --- Specific Error Classes ---

export class BadRequestError extends AppError {
  constructor(message: string = 'Bad Request') {
    super(message, 400);
  }
}

export class UnauthorizedError extends AppError {
  constructor(message: string = 'Unauthorized') {
    super(message, 401);
  }
}

export class NotFoundError extends AppError {
  constructor(message: string = 'Resource Not Found') {
    super(message, 404);
  }
}

export class InternalServerError extends AppError {
  constructor(message: string = 'Internal Server Error') {
    super(message, 500, false); // สังเกตว่า false เพราะนี่คือความผิดปกติของระบบ ไม่ใช่ Operational
  }
}