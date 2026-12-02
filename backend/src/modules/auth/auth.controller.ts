import { Body, Controller, HttpCode, Post, Req, UseGuards } from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { ApiBearerAuth, ApiOperation, ApiResponse, ApiTags } from '@nestjs/swagger';
import { AuthService } from './auth.service';
import {
  ForgotPasswordDto,
  LoginDto,
  RefreshDto,
  RegisterDto,
  ResendOtpDto,
  ResetPasswordDto,
  VerifyOtpDto,
} from './dto/auth.dto';
import { JwtAuthGuard } from './guards/jwt-auth.guard';

@ApiTags('auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @ApiOperation({ summary: 'Créer un nouveau compte client' })
  @ApiResponse({ status: 201, description: 'Compte créé, OTP envoyé par email' })
  @ApiResponse({ status: 409, description: 'Email déjà utilisé' })
  @Post('register')
  register(@Body() dto: RegisterDto) {
    return this.authService.register(dto);
  }

  @ApiOperation({ summary: 'Connexion et obtention des tokens JWT' })
  @ApiResponse({ status: 200, description: 'accessToken + refreshToken retournés' })
  @ApiResponse({ status: 401, description: 'Identifiants incorrects ou email non vérifié' })
  @ApiResponse({ status: 429, description: 'Compte bloqué après 5 tentatives' })
  @HttpCode(200)
  @Post('login')
  login(@Body() dto: LoginDto) {
    return this.authService.login(dto);
  }

  @ApiOperation({ summary: 'Vérifier le code OTP reçu par email' })
  @ApiResponse({ status: 200, description: 'Compte vérifié + tokens émis' })
  @ApiResponse({ status: 400, description: 'Code incorrect / expiré / trop de tentatives' })
  @HttpCode(200)
  @Post('verify-otp')
  verifyOtp(@Body() dto: VerifyOtpDto) {
    return this.authService.verifyOtp(dto);
  }

  @ApiOperation({ summary: 'Renvoyer un nouveau code OTP par email' })
  @HttpCode(200)
  @Post('resend-otp')
  resendOtp(@Body() dto: ResendOtpDto) {
    return this.authService.resendOtp(dto.pendingId);
  }

  @ApiOperation({ summary: 'Demander un code de réinitialisation de mot de passe par email' })
  @HttpCode(200)
  @Post('forgot-password')
  forgotPassword(@Body() dto: ForgotPasswordDto) {
    return this.authService.forgotPassword(dto.email);
  }

  @ApiOperation({ summary: 'Réinitialiser le mot de passe avec le code reçu par email' })
  @ApiResponse({ status: 400, description: 'Code incorrect, expiré ou trop de tentatives' })
  @HttpCode(200)
  @Post('reset-password')
  resetPassword(@Body() dto: ResetPasswordDto) {
    return this.authService.resetPassword(dto);
  }

  @ApiOperation({ summary: 'Rafraîchir le token d\'accès via le refresh token' })
  @ApiResponse({ status: 401, description: 'Refresh token révoqué (logout effectué)' })
  @UseGuards(AuthGuard('jwt-refresh'))
  @HttpCode(200)
  @Post('refresh')
  refresh(@Req() req: any, @Body() _dto: RefreshDto) {
    const { userId, email, role } = req.user;
    return this.authService.refresh(userId, email, role);
  }

  @ApiOperation({ summary: 'Déconnexion — révoque le refresh token en Redis' })
  @ApiBearerAuth('access-token')
  @UseGuards(JwtAuthGuard)
  @HttpCode(200)
  @Post('logout')
  logout(@Req() req: any) {
    return this.authService.logout(req.user.userId);
  }
}
