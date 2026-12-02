import {
  BadRequestException,
  ConflictException,
  HttpException,
  HttpStatus,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as bcrypt from 'bcrypt';
import { randomUUID } from 'crypto';
import Redis from 'ioredis';
import { UsersService } from '../users/users.service';
import { LoginDto, RegisterDto, ResetPasswordDto, VerifyOtpDto } from './dto/auth.dto';
import { MailService } from './mail.service';
import { OtpService } from './otp.service';

@Injectable()
export class AuthService {
  private readonly redis = new Redis({
    host: process.env.REDIS_HOST ?? 'localhost',
    port: Number(process.env.REDIS_PORT ?? 6379),
  });

  private readonly LOGIN_MAX_ATTEMPTS = 5;
  private readonly LOGIN_LOCKOUT_SECONDS = 15 * 60;

  constructor(
    private readonly usersService: UsersService,
    private readonly jwtService: JwtService,
    private readonly mailService: MailService,
    private readonly otpService: OtpService,
  ) {}

  // ─── Register ──────────────────────────────────────────────────────────────
  // User is NOT written to MongoDB here. The pending payload lives in Redis
  // until the OTP is verified; only then is the document persisted.

  async register(dto: RegisterDto) {
    const existing = await this.usersService.findByEmail(dto.email);
    if (existing) {
      throw new ConflictException({
        error: 'EMAIL_TAKEN',
        message: 'Un compte existe déjà avec cet email',
      });
    }

    const existingCin = await this.usersService.findByCin(dto.cin);
    if (existingCin) {
      throw new ConflictException({
        error: 'CIN_TAKEN',
        message: 'Un compte existe déjà avec ce numéro CIN',
      });
    }

    const existingCompte = await this.usersService.findByNumCompte(dto.numCompte);
    if (existingCompte) {
      throw new ConflictException({
        error: 'ACCOUNT_TAKEN',
        message: 'Un compte existe déjà avec ce numéro de compte',
      });
    }

    const passwordHash = await bcrypt.hash(dto.password, 12);
    const pendingId = randomUUID();

    await this.otpService.storePending(pendingId, {
      cin: dto.cin,
      numCompte: dto.numCompte,
      fullName: dto.fullName,
      email: dto.email.toLowerCase(),
      phone: dto.phone,
      passwordHash,
    });

    const otp = this.otpService.generate();
    await this.otpService.store(pendingId, otp);
    await this.mailService.sendOtp(dto.email, otp, dto.fullName);

    return {
      data: { pendingId },
      message: 'Vérifiez votre email pour activer votre compte.',
    };
  }

  // ─── Login ─────────────────────────────────────────────────────────────────

  async login(dto: LoginDto) {
    const lockoutKey  = `login_lockout:${dto.email.toLowerCase()}`;
    const attemptsKey = `login_attempts:${dto.email.toLowerCase()}`;

    const isLocked = await this.redis.get(lockoutKey);
    if (isLocked) {
      throw new HttpException({
        error: 'ACCOUNT_LOCKED',
        message: 'Compte temporairement bloqué après plusieurs tentatives. Réessayez dans 15 minutes.',
      }, HttpStatus.TOO_MANY_REQUESTS);
    }

    const user = await this.usersService.findByEmail(dto.email);
    const passwordMatch = user && await bcrypt.compare(dto.password, user.passwordHash);

    if (!user || !passwordMatch) {
      const attempts = await this.redis.incr(attemptsKey);
      await this.redis.expire(attemptsKey, this.LOGIN_LOCKOUT_SECONDS);

      if (attempts >= this.LOGIN_MAX_ATTEMPTS) {
        await this.redis.set(lockoutKey, '1', 'EX', this.LOGIN_LOCKOUT_SECONDS);
        await this.redis.del(attemptsKey);
        throw new HttpException({
          error: 'ACCOUNT_LOCKED',
          message: 'Trop de tentatives. Compte bloqué pendant 15 minutes.',
        }, HttpStatus.TOO_MANY_REQUESTS);
      }

      const remaining = this.LOGIN_MAX_ATTEMPTS - attempts;
      throw new UnauthorizedException({
        error: 'INVALID_CREDENTIALS',
        message: `Email ou mot de passe incorrect. ${remaining} tentative(s) restante(s).`,
      });
    }

    if (!user.isEmailVerified) {
      throw new UnauthorizedException({
        error: 'EMAIL_NOT_VERIFIED',
        message: 'Veuillez vérifier votre email avant de vous connecter.',
      });
    }

    if (!user.isActive) {
      throw new UnauthorizedException({
        error: 'ACCOUNT_DISABLED',
        message: 'Votre compte a été désactivé. Contactez votre banque pour plus d\'informations.',
      });
    }

    await this.redis.del(attemptsKey, lockoutKey);

    const tokens = await this.issueTokens(String(user._id), user.email, user.role);
    return {
      data: {
        ...tokens,
        user: { id: user._id, fullName: user.fullName, email: user.email, role: user.role },
      },
      message: 'Connexion réussie',
    };
  }

  // ─── OTP Verification ──────────────────────────────────────────────────────
  // OTP valid → read pending payload from Redis → create verified user in MongoDB.

  async verifyOtp(dto: VerifyOtpDto) {
    const valid = await this.otpService.verify(dto.pendingId, dto.otp);
    if (!valid) {
      throw new BadRequestException({
        error: 'INVALID_OTP',
        message: 'Code incorrect, expiré ou trop de tentatives. Demandez un nouveau code.',
      });
    }

    const pending = await this.otpService.getPending(dto.pendingId);
    if (!pending) {
      throw new BadRequestException({
        error: 'SESSION_EXPIRED',
        message: 'Session expirée. Veuillez vous réinscrire.',
      });
    }

    await this.otpService.deletePending(dto.pendingId);

    // Create the user now that the email is confirmed.
    await this.usersService.create({
      cin:          pending.cin          as string,
      numCompte:    pending.numCompte    as string,
      fullName:     pending.fullName     as string,
      email:        pending.email        as string,
      phone:        pending.phone        as string,
      passwordHash: pending.passwordHash as string,
      isEmailVerified: true,
    });

    return {
      data: null,
      message: 'Compte vérifié. Vous pouvez maintenant vous connecter.',
    };
  }

  // ─── Resend OTP ────────────────────────────────────────────────────────────

  async resendOtp(pendingId: string) {
    const pending = await this.otpService.getPending(pendingId);
    if (!pending) {
      throw new BadRequestException({
        error: 'SESSION_EXPIRED',
        message: 'Session expirée. Veuillez vous réinscrire.',
      });
    }

    const otp = this.otpService.generate();
    await this.otpService.store(pendingId, otp);
    // Refresh the pending TTL so the payload outlives the new OTP window.
    await this.otpService.storePending(pendingId, pending);
    await this.mailService.sendOtp(
      pending.email    as string,
      otp,
      pending.fullName as string,
    );
    return { data: null, message: 'Code renvoyé par email' };
  }

  // ─── Forgot / Reset Password ───────────────────────────────────────────────
  // Reuses the OTP + Redis infra above, keyed by the real userId instead of a
  // registration pendingId. Always returns a generic success message so the
  // endpoint can't be used to enumerate registered emails.

  async forgotPassword(email: string) {
    const user = await this.usersService.findByEmail(email);
    if (user) {
      const otp = this.otpService.generate();
      await this.otpService.store(String(user._id), otp);
      await this.mailService.sendPasswordResetOtp(user.email, otp, user.fullName);
    }
    return {
      data: null,
      message: 'Si un compte existe avec cet email, un code de réinitialisation a été envoyé.',
    };
  }

  async resetPassword(dto: ResetPasswordDto) {
    const user = await this.usersService.findByEmail(dto.email);
    const valid = user ? await this.otpService.verify(String(user._id), dto.otp) : false;
    if (!user || !valid) {
      throw new BadRequestException({
        error: 'INVALID_OTP',
        message: 'Code incorrect, expiré ou trop de tentatives.',
      });
    }

    await this.usersService.setPassword(String(user._id), dto.newPassword);
    return { data: null, message: 'Mot de passe réinitialisé avec succès' };
  }

  // ─── Token Refresh ─────────────────────────────────────────────────────────

  async refresh(userId: string, email: string, role: string) {
    const stored = await this.redis.get(`refresh:${userId}`);
    if (!stored) {
      throw new UnauthorizedException({
        error: 'REFRESH_TOKEN_REVOKED',
        message: 'Session expirée. Veuillez vous reconnecter.',
      });
    }
    const tokens = await this.issueTokens(userId, email, role);
    return { data: tokens, message: 'Token rafraîchi' };
  }

  // ─── Logout ────────────────────────────────────────────────────────────────

  async logout(userId: string) {
    await this.redis.del(`refresh:${userId}`);
    return { data: null, message: 'Déconnexion réussie' };
  }

  // ─── Helpers ───────────────────────────────────────────────────────────────

  private async issueTokens(sub: string, email: string, role: string) {
    const accessSecret  = process.env.JWT_ACCESS_SECRET;
    const refreshSecret = process.env.JWT_REFRESH_SECRET;

    if (!accessSecret || !refreshSecret) {
      throw new Error('JWT secrets are not configured. Set JWT_ACCESS_SECRET and JWT_REFRESH_SECRET in .env');
    }

    const payload = { sub, email, role };
    const [accessToken, refreshToken] = await Promise.all([
      this.jwtService.signAsync(payload, {
        secret: accessSecret,
        expiresIn: process.env.JWT_ACCESS_EXPIRY ?? '1h',
      }),
      this.jwtService.signAsync(payload, {
        secret: refreshSecret,
        expiresIn: process.env.JWT_REFRESH_EXPIRY ?? '7d',
      }),
    ]);

    await this.redis.set(`refresh:${sub}`, refreshToken, 'EX', 7 * 24 * 60 * 60);
    return { accessToken, refreshToken };
  }
}
