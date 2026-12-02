import { BadRequestException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { Claim, ClaimDocument } from '../claims/schemas/claim.schema';
import { User, UserDocument } from '../users/schemas/user.schema';
import { ChatSession, ChatSessionDocument } from '../chatbot/schemas/chat-session.schema';
import { WorkflowService } from '../workflow/workflow.service';
import { NotificationsService } from '../notifications/notifications.service';
import { MessagingService } from '../messaging/messaging.service';
import {
  AdminListConversationsQueryDto,
  AdminStartConversationDto,
  ReactToMessageDto,
  SendMessageDto,
} from '../messaging/dto/messaging.dto';
import {
  AdminListClaimsQueryDto,
  AdminListSessionsQueryDto,
  AdminListUsersQueryDto,
  BroadcastNotificationDto,
  TransitionClaimDto,
} from './dto/admin.dto';

@Injectable()
export class AdminService {
  constructor(
    @InjectModel(Claim.name) private readonly claimModel: Model<ClaimDocument>,
    @InjectModel(User.name) private readonly userModel: Model<UserDocument>,
    @InjectModel(ChatSession.name) private readonly chatSessionModel: Model<ChatSessionDocument>,
    private readonly workflowService: WorkflowService,
    private readonly notificationsService: NotificationsService,
    private readonly messagingService: MessagingService,
  ) {}

  // ─── Claims ────────────────────────────────────────────────────────────────

  async listClaims(query: AdminListClaimsQueryDto) {
    const filter: Record<string, unknown> = {};
    if (query.status) filter.status = query.status;
    if (query.category) filter.category = query.category;
    if (query.priority) filter.priority = query.priority;
    if (query.assignedAgentId) filter.assignedAgentId = new Types.ObjectId(query.assignedAgentId);
    if (query.search) filter.$text = { $search: query.search };

    const skip = (query.page - 1) * query.limit;
    const sort: Record<string, 1 | -1> = { [query.sortBy]: query.sortOrder === 'asc' ? 1 : -1 };

    const [items, total] = await Promise.all([
      this.claimModel
        .find(filter)
        .sort(sort)
        .skip(skip)
        .limit(query.limit)
        .populate('clientId', 'fullName email cin')
        .populate('assignedAgentId', 'fullName email')
        .exec(),
      this.claimModel.countDocuments(filter).exec(),
    ]);

    return {
      data: items,
      meta: { total, page: query.page, limit: query.limit, totalPages: Math.ceil(total / query.limit) },
    };
  }

  async getClaim(id: string) {
    const claim = await this.claimModel
      .findById(id)
      .populate('clientId', 'fullName email cin phone')
      .populate('assignedAgentId', 'fullName email')
      .exec();
    if (!claim) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });
    return { data: claim };
  }

  async transitionClaim(id: string, dto: TransitionClaimDto, actorId: string) {
    const claim = await this.workflowService.transition(id, dto.status, actorId, dto.comment);
    await this.notificationsService.enqueue({
      userId: String(claim.clientId),
      claimId: id,
      type: 'CLAIM_STATUS_CHANGED',
      title: 'Mise à jour de votre réclamation',
      body: `Votre réclamation ${claim.reference} est maintenant : ${dto.status}.`,
    });
    return { data: claim, message: 'Statut mis à jour' };
  }

  async assignClaim(id: string, agentId: string) {
    const agent = await this.userModel.findById(agentId).exec();
    if (!agent || !['AGENT', 'ADMIN'].includes(agent.role)) {
      throw new BadRequestException({ error: 'INVALID_AGENT', message: "L'utilisateur choisi n'est pas un agent" });
    }
    const claim = await this.claimModel.findById(id).exec();
    if (!claim) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });

    claim.assignedAgentId = agent._id as Types.ObjectId;
    await claim.save();
    await this.notificationsService.enqueue({
      userId: String(claim.clientId),
      claimId: id,
      type: 'CLAIM_ASSIGNED',
      title: 'Réclamation prise en charge',
      body: `Votre réclamation ${claim.reference} a été assignée à un conseiller.`,
    });
    return { data: claim, message: 'Réclamation assignée' };
  }

  async deleteClaim(id: string) {
    const claim = await this.claimModel.findByIdAndDelete(id).exec();
    if (!claim) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });
    await Promise.all([
      this.workflowService.deleteByClaimId(id),
      this.notificationsService.deleteByClaimId(id),
    ]);
    return { message: 'Réclamation supprimée' };
  }

  // ─── Users ─────────────────────────────────────────────────────────────────

  async listUsers(query: AdminListUsersQueryDto) {
    const filter: Record<string, unknown> = {};
    if (query.role) filter.role = query.role;
    if (query.search) {
      const re = new RegExp(query.search.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'i');
      filter.$or = [{ fullName: re }, { email: re }, { cin: re }];
    }

    const skip = (query.page - 1) * query.limit;
    const [items, total] = await Promise.all([
      this.userModel
        .find(filter)
        .select('-passwordHash -fcmTokens -__v')
        .sort({ createdAt: -1 })
        .skip(skip)
        .limit(query.limit)
        .exec(),
      this.userModel.countDocuments(filter).exec(),
    ]);

    return {
      data: items,
      meta: { total, page: query.page, limit: query.limit, totalPages: Math.ceil(total / query.limit) },
    };
  }

  async getUser(id: string) {
    const user = await this.userModel.findById(id).select('-passwordHash -fcmTokens -__v').exec();
    if (!user) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Utilisateur introuvable' });
    const [claimsCount, resolvedCount] = await Promise.all([
      this.claimModel.countDocuments({ clientId: user._id }).exec(),
      this.claimModel.countDocuments({ clientId: user._id, status: { $in: ['RESOLUE', 'CLOTUREE'] } }).exec(),
    ]);
    return { data: { ...user.toObject(), claimsCount, resolvedCount } };
  }

  async updateUserRole(id: string, role: string, actorId: string) {
    if (id === actorId) {
      throw new ForbiddenException({ error: 'SELF_ROLE_CHANGE', message: 'Vous ne pouvez pas modifier votre propre rôle' });
    }
    const user = await this.userModel
      .findByIdAndUpdate(id, { role }, { new: true })
      .select('-passwordHash -fcmTokens -__v')
      .exec();
    if (!user) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Utilisateur introuvable' });
    return { data: user, message: 'Rôle mis à jour' };
  }

  async updateUserStatus(id: string, isActive: boolean, actorId: string) {
    if (id === actorId) {
      throw new ForbiddenException({ error: 'SELF_STATUS_CHANGE', message: 'Vous ne pouvez pas désactiver votre propre compte' });
    }
    const user = await this.userModel
      .findByIdAndUpdate(id, { isActive }, { new: true })
      .select('-passwordHash -fcmTokens -__v')
      .exec();
    if (!user) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Utilisateur introuvable' });
    return { data: user, message: isActive ? 'Compte activé' : 'Compte désactivé' };
  }

  async deleteUser(id: string, actorId: string) {
    if (id === actorId) {
      throw new ForbiddenException({ error: 'SELF_DELETE', message: 'Vous ne pouvez pas supprimer votre propre compte' });
    }
    const user = await this.userModel.findById(id).exec();
    if (!user) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Utilisateur introuvable' });

    if (user.role === 'CLIENT') {
      const claims = await this.claimModel.find({ clientId: user._id }).select('_id').exec();
      await Promise.all(
        claims.map((claim) => {
          const claimId = String(claim._id);
          return Promise.all([
            this.workflowService.deleteByClaimId(claimId),
            this.notificationsService.deleteByClaimId(claimId),
          ]);
        }),
      );
      if (claims.length > 0) {
        await this.claimModel.deleteMany({ clientId: user._id }).exec();
      }
      await this.messagingService.deleteByClientId(id);
      await this.notificationsService.deleteAll(id);
      await this.chatSessionModel.deleteMany({ userId: user._id }).exec();
    } else {
      await this.claimModel.updateMany({ assignedAgentId: user._id }, { $unset: { assignedAgentId: 1 } }).exec();
      await this.messagingService.unassignStaff(id);
    }

    await this.userModel.deleteOne({ _id: user._id }).exec();
    return { message: 'Utilisateur supprimé' };
  }

  async listAgents() {
    const agents = await this.userModel
      .find({ role: { $in: ['AGENT', 'ADMIN'] }, isActive: true })
      .select('fullName email role')
      .sort({ fullName: 1 })
      .exec();
    return { data: agents };
  }

  // ─── Notifications ───────────────────────────────────────────────────────────

  async broadcastNotification(dto: BroadcastNotificationDto) {
    if (dto.userId) {
      await this.notificationsService.enqueue({
        userId: dto.userId,
        type: 'ADMIN_BROADCAST',
        title: dto.title,
        body: dto.body,
      });
      return { message: 'Notification envoyée' };
    }

    if (dto.userIds && dto.userIds.length > 0) {
      const uniqueIds = Array.from(new Set(dto.userIds));
      await Promise.all(
        uniqueIds.map((userId) =>
          this.notificationsService.enqueue({
            userId,
            type: 'ADMIN_BROADCAST',
            title: dto.title,
            body: dto.body,
          }),
        ),
      );
      return { message: `Notification envoyée à ${uniqueIds.length} utilisateur(s)` };
    }

    const clients = await this.userModel.find({ role: 'CLIENT', isActive: true }).select('_id').exec();
    await Promise.all(
      clients.map((c) =>
        this.notificationsService.enqueue({
          userId: String(c._id),
          type: 'ADMIN_BROADCAST',
          title: dto.title,
          body: dto.body,
        }),
      ),
    );
    return { message: `Notification envoyée à ${clients.length} client(s)` };
  }

  // ─── Messaging ───────────────────────────────────────────────────────────────

  listConversations(query: AdminListConversationsQueryDto) {
    return this.messagingService.adminListConversations(query);
  }

  getConversation(id: string) {
    return this.messagingService.adminGetConversation(id);
  }

  sendConversationMessage(id: string, staffId: string, dto: SendMessageDto) {
    return this.messagingService.adminSendMessage(id, staffId, dto.content, dto.claimId);
  }

  startConversation(staffId: string, dto: AdminStartConversationDto) {
    return this.messagingService.adminStartConversation(dto.clientId, staffId, dto.content, dto.claimId);
  }

  reactToMessage(conversationId: string, staffId: string, messageId: string, dto: ReactToMessageDto) {
    return this.messagingService.adminReact(conversationId, staffId, messageId, dto.emoji);
  }

  async deleteConversation(id: string) {
    await this.messagingService.adminDeleteConversation(id);
    return { message: 'Conversation supprimée' };
  }

  // ─── Chatbot logs ────────────────────────────────────────────────────────────

  async listChatSessions(query: AdminListSessionsQueryDto) {
    const skip = (query.page - 1) * query.limit;
    const [items, total] = await Promise.all([
      this.chatSessionModel
        .find({ 'messages.0': { $exists: true } })
        .sort({ updatedAt: -1 })
        .skip(skip)
        .limit(query.limit)
        .populate('userId', 'fullName email')
        .select('userId messages createdAt updatedAt')
        .exec(),
      this.chatSessionModel.countDocuments({ 'messages.0': { $exists: true } }).exec(),
    ]);

    const data = items.map((s) => ({
      _id: s._id,
      user: s.userId,
      messageCount: s.messages.length,
      lastMessage: s.messages[s.messages.length - 1],
      updatedAt: (s as unknown as { updatedAt: Date }).updatedAt,
    }));

    return { data, meta: { total, page: query.page, limit: query.limit, totalPages: Math.ceil(total / query.limit) } };
  }

  async getChatSession(id: string) {
    const session = await this.chatSessionModel.findById(id).populate('userId', 'fullName email').exec();
    if (!session) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Session introuvable' });
    return { data: session };
  }

  async deleteChatSession(id: string) {
    const session = await this.chatSessionModel.findByIdAndDelete(id).exec();
    if (!session) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Session introuvable' });
    return { message: 'Session supprimée' };
  }

  // ─── Dashboard stats ─────────────────────────────────────────────────────────

  async dashboardStats() {
    const [byStatus, byCategory, byPriority, totals, agentWorkload, volume, ratingAgg] = await Promise.all([
      this.claimModel.aggregate([{ $group: { _id: '$status', count: { $sum: 1 } } }]),
      this.claimModel.aggregate([{ $group: { _id: '$category', count: { $sum: 1 } } }]),
      this.claimModel.aggregate([{ $group: { _id: '$priority', count: { $sum: 1 } } }]),
      Promise.all([
        this.claimModel.countDocuments().exec(),
        this.userModel.countDocuments({ role: 'CLIENT' }).exec(),
        this.userModel.countDocuments({ role: { $in: ['AGENT', 'ADMIN'] } }).exec(),
        this.userModel.countDocuments({ createdAt: { $gte: new Date(Date.now() - 7 * 86400000) } }).exec(),
      ]),
      this.claimModel.aggregate([
        { $match: { assignedAgentId: { $exists: true }, status: { $nin: ['RESOLUE', 'CLOTUREE', 'REJETEE'] } } },
        { $group: { _id: '$assignedAgentId', count: { $sum: 1 } } },
        { $lookup: { from: 'users', localField: '_id', foreignField: '_id', as: 'agent' } },
        { $unwind: '$agent' },
        { $project: { count: 1, fullName: '$agent.fullName' } },
      ]),
      this.claimModel.aggregate([
        { $match: { createdAt: { $gte: new Date(Date.now() - 14 * 86400000) } } },
        { $group: { _id: { $dateToString: { format: '%Y-%m-%d', date: '$createdAt' } }, count: { $sum: 1 } } },
        { $sort: { _id: 1 } },
      ]),
      this.claimModel.aggregate([
        { $match: { rating: { $exists: true } } },
        { $group: { _id: null, avg: { $avg: '$rating' }, count: { $sum: 1 } } },
      ]),
    ]);

    const closedClaims = await this.claimModel
      .find({ status: { $in: ['RESOLUE', 'CLOTUREE'] }, closedAt: { $exists: true } })
      .select('closedAt slaDeadline')
      .exec();
    const withinSla = closedClaims.filter((c) => c.closedAt && c.slaDeadline && c.closedAt <= c.slaDeadline).length;
    const slaCompliance = closedClaims.length > 0 ? Math.round((withinSla / closedClaims.length) * 100) : null;

    const [totalClaims, totalClients, totalAgents, newUsersThisWeek] = totals;

    return {
      data: {
        totalClaims,
        totalClients,
        totalAgents,
        newUsersThisWeek,
        byStatus: Object.fromEntries(byStatus.map((r) => [r._id, r.count])),
        byCategory: Object.fromEntries(byCategory.map((r) => [r._id, r.count])),
        byPriority: Object.fromEntries(byPriority.map((r) => [r._id, r.count])),
        agentWorkload: agentWorkload.map((r) => ({ agentId: r._id, fullName: r.fullName, count: r.count })),
        volumeLast14Days: volume.map((r) => ({ date: r._id, count: r.count })),
        slaCompliance,
        averageRating: ratingAgg[0]?.avg ?? null,
        ratingCount: ratingAgg[0]?.count ?? 0,
      },
    };
  }
}
