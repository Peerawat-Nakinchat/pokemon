// src/modules/auth/application/register.use-case.ts
import { IUserRepository } from '../domain/user.repository.interface';
import { PasswordService } from '../infrastructure/password.service';
import { BadRequestError } from '../../../core/errors/app.error';

export interface RegisterDTO {
  email: string;
  username: string;
  password: string;
}

export class RegisterUseCase {
  constructor(
    private userRepository: IUserRepository,
    private passwordService: PasswordService
  ) {}

  async execute(dto: RegisterDTO) {
    const existingEmail = await this.userRepository.findByEmail(dto.email);
    if (existingEmail) {
      throw new BadRequestError('Email is already registered');
    }

    const existingUsername = await this.userRepository.findByUsername(dto.username);
    if (existingUsername) {
      throw new BadRequestError('Username is already taken');
    }

    const hashedPassword = await this.passwordService.hash(dto.password);

    const newUser = await this.userRepository.create({
      email: dto.email,
      username: dto.username,
      passwordHash: hashedPassword,
    });

    const { passwordHash, ...userWithoutPassword } = newUser;
    return userWithoutPassword;
  }
}