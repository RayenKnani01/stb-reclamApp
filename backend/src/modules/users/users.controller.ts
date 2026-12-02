import { Body, Controller, Get, Put, Req, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiBody, ApiOperation, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { ChangePasswordDto, UpdatePreferencesDto, UpdateProfileDto } from './dto/user.dto';
import { UsersService } from './users.service';

@ApiTags('users')
@Controller('users')
@ApiBearerAuth('access-token')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private readonly usersService: UsersService) {}

  @ApiOperation({ summary: 'Profil complet de l\'utilisateur connecté' })
  @Get('me')
  getProfile(@Req() req: any) {
    return this.usersService.getProfile(req.user.userId);
  }

  @ApiOperation({ summary: 'Mettre à jour le nom et/ou le téléphone' })
  @Put('me')
  updateProfile(@Req() req: any, @Body() dto: UpdateProfileDto) {
    return this.usersService.updateProfile(req.user.userId, dto);
  }

  @ApiOperation({ summary: 'Changer le mot de passe' })
  @Put('me/password')
  changePassword(@Req() req: any, @Body() dto: ChangePasswordDto) {
    return this.usersService.changePassword(req.user.userId, dto);
  }

  @ApiOperation({ summary: 'Mettre à jour les préférences de notification et d\'affichage' })
  @Put('me/preferences')
  updatePreferences(@Req() req: any, @Body() dto: UpdatePreferencesDto) {
    return this.usersService.updatePreferences(req.user.userId, dto);
  }

  @ApiOperation({ summary: 'Enregistrer ou mettre à jour le token FCM de l\'appareil' })
  @ApiBody({ schema: { example: { fcmToken: 'eFkX9...' } } })
  @Put('fcm-token')
  async updateFcmToken(@Req() req: any, @Body('fcmToken') fcmToken: string) {
    await this.usersService.addFcmToken(req.user.userId, fcmToken);
    return { message: 'Token FCM mis à jour' };
  }
}
