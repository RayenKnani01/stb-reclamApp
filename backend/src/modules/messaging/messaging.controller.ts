import { Body, Controller, Get, Param, Post, Req, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { MessagingService } from './messaging.service';
import { ReactToMessageDto, SendMessageDto } from './dto/messaging.dto';

@ApiTags('messaging')
@ApiBearerAuth('access-token')
@UseGuards(JwtAuthGuard)
@Controller('messaging')
export class MessagingController {
  constructor(private readonly messagingService: MessagingService) {}

  @ApiOperation({ summary: 'Récupérer (ou créer) sa conversation avec la STB' })
  @Get('conversation')
  getConversation(@Req() req: any) {
    return this.messagingService.getOrCreateForClient(req.user.userId);
  }

  @ApiOperation({ summary: 'Envoyer un message à la STB' })
  @Post('conversation/messages')
  sendMessage(@Req() req: any, @Body() dto: SendMessageDto) {
    return this.messagingService.clientSendMessage(req.user.userId, dto.content);
  }

  @ApiOperation({ summary: 'Réagir (ou changer sa réaction) à un message' })
  @Post('conversation/messages/:messageId/react')
  react(@Req() req: any, @Param('messageId') messageId: string, @Body() dto: ReactToMessageDto) {
    return this.messagingService.clientReact(req.user.userId, messageId, dto.emoji);
  }
}
