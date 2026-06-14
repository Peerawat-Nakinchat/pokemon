// src/modules/auth/presentation/auth.controller.ts
import { Request, Response, NextFunction } from "express";
import { logger } from "../../../core/logger";
import { ZodError } from "zod";

import { LoginUseCase } from "../application/login.use-case";
import { loginSchema } from "./auth.schema";
import { RegisterUseCase } from "../application/register.use-case";
import { registerSchema } from "./auth.schema";

export class AuthController {
  // รับ Use Case เข้ามาผ่าน Constructor
  constructor(
    private registerUseCase: RegisterUseCase,
    private loginUseCase: LoginUseCase,
  ) {}

  //Helper function
  private setCookies(res: Response, accessToken: string, refreshToken: string) {
    const isProduction = process.env.NODE_ENV === "production";

    const cookieOptions = {
      httpOnly: true,
      secure: isProduction,
      sameSite: "strict" as const,
    };

    // ส่ง Access Token (อายุ 15 นาที)
    res.cookie("accessToken", accessToken, {
      ...cookieOptions,
      maxAge: 15 * 60 * 1000,
    });

    // ส่ง Refresh Token (อายุ 7 วัน)
    res.cookie("refreshToken", refreshToken, {
      ...cookieOptions,
      maxAge: 7 * 24 * 60 * 60 * 1000,
    });
  }

  //register
  register = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const validatedData = registerSchema.parse({ body: req.body });

      logger.info(
        `Processing registration for user: ${validatedData.body.email}`,
      );
      const user = await this.registerUseCase.execute(validatedData.body);

      res.status(201).json({
        status: "success",
        message: "User registered successfully",
        data: { user },
      });
    } catch (error: unknown) {
      if (error instanceof ZodError) {
        return res.status(400).json({
          status: "error",
          message: "Validation failed",
          errors: error.issues.map((issue) => ({
            path: issue.path.join("."),
            message: issue.message,
          })),
        });
      }
      next(error);
    }
  };

  //login
  login = async (req: Request, res: Response, next: NextFunction) => {
    try {
      const validatedData = loginSchema.parse({ body: req.body });

      const result = await this.loginUseCase.execute(validatedData.body);

      this.setCookies(res, result.tokens.accessToken, result.tokens.refreshToken);

      res.status(200).json({
        status: 'success',
        message: 'Logged in successfully',
        data: { user: result.user }, 
      });
    } catch (error) {
      if (error instanceof ZodError) {
        return res.status(400).json({
          status: "error",
          message: "Validation failed",
          errors: error.issues.map((e) => ({
            path: e.path.join("."),
            message: e.message,
          })),
        });
      }
      next(error);
    }
  };

  //logout
  logout = async (req: Request, res: Response, next: NextFunction) => {
    try {
      // สั่งเคลียร์ Cookie ทิ้ง
      res.clearCookie('accessToken');
      res.clearCookie('refreshToken');
      
      res.status(200).json({
        status: 'success',
        message: 'Logged out successfully',
      });
    } catch (error) {
      next(error);
    }
  };

}
