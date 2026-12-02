import {
  Body,
  Controller,
  Delete,
  Get,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiBody, ApiOperation, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { ChatbotService } from './chatbot.service';

@ApiTags('chatbot')
@ApiBearerAuth('access-token')
@UseGuards(JwtAuthGuard)
@Controller('chatbot')
export class ChatbotController {
  constructor(private readonly service: ChatbotService) {}

  @ApiOperation({ summary: 'Envoyer un message à l\'assistant IA' })
  @ApiBody({ schema: { example: { message: 'Quel est le statut de ma réclamation STB-20260630-0001 ?' } } })
  @Post('message')
  message(@Req() req: any, @Body('message') message: string) {
    return this.service.message(req.user.userId, message);
  }

  @ApiOperation({ summary: 'Récupérer l\'historique de la session chatbot' })
  @Get('history')
  history(@Req() req: any) {
    return this.service.history(req.user.userId);
  }

  @ApiOperation({ summary: 'Effacer l\'historique de la session chatbot' })
  @Delete('session')
  clear(@Req() req: any) {
    return this.service.clear(req.user.userId);
  }
}
