import { Body, Controller, Delete, Get, Param, Patch, Post, Query, Req, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../../common/decorators/roles.decorator';
import { AdminService } from './admin.service';
import {
  AdminListClaimsQueryDto,
  AdminListSessionsQueryDto,
  AdminListUsersQueryDto,
  AssignClaimDto,
  BroadcastNotificationDto,
  TransitionClaimDto,
  UpdateUserRoleDto,
  UpdateUserStatusDto,
} from './dto/admin.dto';
import {
  AdminListConversationsQueryDto,
  AdminStartConversationDto,
  ReactToMessageDto,
  SendMessageDto,
} from '../messaging/dto/messaging.dto';

@ApiTags('admin')
@ApiBearerAuth('access-token')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('ADMIN', 'AGENT')
@Controller('admin')
export class AdminController {
  constructor(private readonly adminService: AdminService) {}

  // ─── Claims ────────────────────────────────────────────────────────────────

  @ApiOperation({ summary: '[Admin] Lister toutes les réclamations' })
  @Get('claims')
  listClaims(@Query() query: AdminListClaimsQueryDto) {
    return this.adminService.listClaims(query);
  }

  @ApiOperation({ summary: '[Admin] Détail d\'une réclamation' })
  @Get('claims/:id')
  getClaim(@Param('id') id: string) {
    return this.adminService.getClaim(id);
  }

  @ApiOperation({ summary: '[Admin] Changer le statut d\'une réclamation' })
  @Patch('claims/:id/status')
  transitionClaim(@Req() req: any, @Param('id') id: string, @Body() dto: TransitionClaimDto) {
    return this.adminService.transitionClaim(id, dto, req.user.userId);
  }

  @ApiOperation({ summary: '[Admin] Assigner une réclamation à un agent' })
  @Patch('claims/:id/assign')
  assignClaim(@Param('id') id: string, @Body() dto: AssignClaimDto) {
    return this.adminService.assignClaim(id, dto.agentId);
  }

  @ApiOperation({ summary: '[Admin] Supprimer une réclamation' })
  @Roles('ADMIN')
  @Delete('claims/:id')
  deleteClaim(@Param('id') id: string) {
    return this.adminService.deleteClaim(id);
  }

  // ─── Users ─────────────────────────────────────────────────────────────────

  @ApiOperation({ summary: '[Admin] Lister les utilisateurs' })
  @Get('users')
  listUsers(@Query() query: AdminListUsersQueryDto) {
    return this.adminService.listUsers(query);
  }

  @ApiOperation({ summary: '[Admin] Liste des agents/admins actifs (pour assignation)' })
  @Get('agents')
  listAgents() {
    return this.adminService.listAgents();
  }

  @ApiOperation({ summary: '[Admin] Détail d\'un utilisateur' })
  @Get('users/:id')
  getUser(@Param('id') id: string) {
    return this.adminService.getUser(id);
  }

  @ApiOperation({ summary: '[Admin] Changer le rôle d\'un utilisateur' })
  @Roles('ADMIN')
  @Patch('users/:id/role')
  updateUserRole(@Req() req: any, @Param('id') id: string, @Body() dto: UpdateUserRoleDto) {
    return this.adminService.updateUserRole(id, dto.role, req.user.userId);
  }

  @ApiOperation({ summary: '[Admin] Activer/désactiver un utilisateur' })
  @Roles('ADMIN')
  @Patch('users/:id/status')
  updateUserStatus(@Req() req: any, @Param('id') id: string, @Body() dto: UpdateUserStatusDto) {
    return this.adminService.updateUserStatus(id, dto.isActive, req.user.userId);
  }

  @ApiOperation({ summary: '[Admin] Supprimer un utilisateur (cascade sur ses données liées)' })
  @Roles('ADMIN')
  @Delete('users/:id')
  deleteUser(@Req() req: any, @Param('id') id: string) {
    return this.adminService.deleteUser(id, req.user.userId);
  }

  // ─── Notifications ───────────────────────────────────────────────────────────

  @ApiOperation({ summary: '[Admin] Diffuser une notification (à un utilisateur ou tous les clients)' })
  @Post('notifications/broadcast')
  broadcast(@Body() dto: BroadcastNotificationDto) {
    return this.adminService.broadcastNotification(dto);
  }

  // ─── Messaging ───────────────────────────────────────────────────────────────

  @ApiOperation({ summary: '[Admin] Démarrer une conversation avec un client (optionnellement liée à une réclamation)' })
  @Post('messaging/start')
  startConversation(@Req() req: any, @Body() dto: AdminStartConversationDto) {
    return this.adminService.startConversation(req.user.userId, dto);
  }

  @ApiOperation({ summary: '[Admin] Lister les conversations clients' })
  @Get('messaging/conversations')
  listConversations(@Query() query: AdminListConversationsQueryDto) {
    return this.adminService.listConversations(query);
  }

  @ApiOperation({ summary: '[Admin] Détail d\'une conversation' })
  @Get('messaging/conversations/:id')
  getConversation(@Param('id') id: string) {
    return this.adminService.getConversation(id);
  }

  @ApiOperation({ summary: '[Admin] Répondre à un client' })
  @Post('messaging/conversations/:id/messages')
  sendConversationMessage(@Req() req: any, @Param('id') id: string, @Body() dto: SendMessageDto) {
    return this.adminService.sendConversationMessage(id, req.user.userId, dto);
  }

  @ApiOperation({ summary: '[Admin] Réagir à un message' })
  @Post('messaging/conversations/:id/messages/:messageId/react')
  reactToMessage(
    @Req() req: any,
    @Param('id') id: string,
    @Param('messageId') messageId: string,
    @Body() dto: ReactToMessageDto,
  ) {
    return this.adminService.reactToMessage(id, req.user.userId, messageId, dto);
  }

  @ApiOperation({ summary: '[Admin] Supprimer une conversation' })
  @Roles('ADMIN')
  @Delete('messaging/conversations/:id')
  deleteConversation(@Param('id') id: string) {
    return this.adminService.deleteConversation(id);
  }

  // ─── Chatbot logs ────────────────────────────────────────────────────────────

  @ApiOperation({ summary: '[Admin] Lister les sessions du chatbot' })
  @Get('chatbot/sessions')
  listChatSessions(@Query() query: AdminListSessionsQueryDto) {
    return this.adminService.listChatSessions(query);
  }

  @ApiOperation({ summary: '[Admin] Détail d\'une session de chatbot' })
  @Get('chatbot/sessions/:id')
  getChatSession(@Param('id') id: string) {
    return this.adminService.getChatSession(id);
  }

  @ApiOperation({ summary: '[Admin] Supprimer une session de chatbot' })
  @Roles('ADMIN')
  @Delete('chatbot/sessions/:id')
  deleteChatSession(@Param('id') id: string) {
    return this.adminService.deleteChatSession(id);
  }

  // ─── Dashboard ───────────────────────────────────────────────────────────────

  @ApiOperation({ summary: '[Admin] Statistiques du tableau de bord' })
  @Get('dashboard/stats')
  dashboardStats() {
    return this.adminService.dashboardStats();
  }
}
