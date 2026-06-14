// src/modules/auth/presentation/auth.routes.ts
import { Router } from 'express';
import { AuthController } from './auth.controller';
import { RegisterUseCase } from '../application/register.use-case';
import { UserRepository } from '../infrastructure/user.repository';
import { PasswordService } from '../infrastructure/password.service';
import { LoginUseCase } from '../application/login.use-case';
import { TokenService } from '../infrastructure/token.service';
import { RefreshTokenRepository } from '../infrastructure/refresh-token.repository';

const router = Router();
// สร้างอินสแตนซ์ของ Repository และ Service ที่จำเป็น
const userRepository = new UserRepository();
const passwordService = new PasswordService();
const tokenService = new TokenService();
const refreshTokenRepo = new RefreshTokenRepository();

// สร้าง Use Case และ Controller
const registerUseCase = new RegisterUseCase(userRepository, passwordService);
const loginUseCase = new LoginUseCase(userRepository, passwordService, tokenService, refreshTokenRepo);

// สร้างอินสแตนซ์ของ Controller โดยส่ง Use Case เข้าไป
const authController = new AuthController(registerUseCase, loginUseCase);


router.post('/register', authController.register);
router.post('/login', authController.login);
router.post('/logout', authController.logout);


export const authRoutes = router;