import { Controller, Delete, Get, Param, Patch, Post, Req, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { NotificationsService } from './notifications.service';

@ApiTags('notifications')
@ApiBearerAuth('access-token')
@UseGuards(JwtAuthGuard)
@Controller('notifications')
export class NotificationsController {
  constructor(private readonly service: NotificationsService) {}

  @ApiOperation({ summary: 'Lister les notifications de l\'utilisateur' })
  @Get()
  async list(@Req() req: any) {
    return { data: await this.service.list(req.user.userId) };
  }

  @ApiOperation({ summary: 'Marquer une notification comme lue' })
  @Patch(':id/read')
  async markAsRead(@Req() req: any, @Param('id') id: string) {
    const notification = await this.service.markAsRead(req.user.userId, id);
    return { data: notification, message: 'Notification marquée comme lue' };
  }

  @ApiOperation({ summary: 'Marquer toutes les notifications comme lues' })
  @Post('read-all')
  async markAllRead(@Req() req: any) {
    await this.service.markAllRead(req.user.userId);
    return { message: 'Toutes les notifications ont été marquées comme lues' };
  }

  @ApiOperation({ summary: 'Supprimer une notification' })
  @Delete(':id')
  async deleteOne(@Req() req: any, @Param('id') id: string) {
    await this.service.deleteOne(req.user.userId, id);
    return { message: 'Notification supprimée' };
  }

  @ApiOperation({ summary: 'Supprimer toutes les notifications' })
  @Delete()
  async deleteAll(@Req() req: any) {
    await this.service.deleteAll(req.user.userId);
    return { message: 'Toutes les notifications ont été supprimées' };
  }
}
