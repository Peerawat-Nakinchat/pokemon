// src/modules/auth/application/login.use-case.ts
import { IUserRepository } from '../domain/user.repository.interface';
import { PasswordService } from '../infrastructure/password.service';
import { TokenService } from '../infrastructure/token.service';
import { RefreshTokenRepository } from '../infrastructure/refresh-token.repository';
import { UnauthorizedError } from '../../../core/errors/app.error';

export interface LoginDTO {
  email: string;
  password: string;
}

export class LoginUseCase {
  constructor(
    private userRepository: IUserRepository,
    private passwordService: PasswordService,
    private tokenService: TokenService,
    private refreshTokenRepo: RefreshTokenRepository
  ) {}

  async execute(dto: LoginDTO) {
    const user = await this.userRepository.findByEmail(dto.email);
    if (!user) {
      throw new UnauthorizedError('Invalid email or password');
    }

    const isPasswordValid = await this.passwordService.compare(dto.password, user.passwordHash);
    if (!isPasswordValid) {
      throw new UnauthorizedError('Invalid email or password');
    }

    const accessToken = this.tokenService.generateAccessToken({ userId: user.id });
    const refreshToken = this.tokenService.generateRefreshToken({ userId: user.id });

    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 7);
    
    await this.refreshTokenRepo.save(user.id, refreshToken, expiresAt);
    const { passwordHash, ...userWithoutPassword } = user;
    
    return {
      user: userWithoutPassword,
      tokens: {
        accessToken,
        refreshToken
      }
    };
  }
}