import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { Conversation, ConversationDocument } from './schemas/conversation.schema';
import { Claim, ClaimDocument } from '../claims/schemas/claim.schema';
import { User, UserDocument } from '../users/schemas/user.schema';
import { RealtimeService } from '../realtime/realtime.service';
import { NotificationsService } from '../notifications/notifications.service';
import { AdminListConversationsQueryDto } from './dto/messaging.dto';

@Injectable()
export class MessagingService {
  constructor(
    @InjectModel(Conversation.name) private readonly model: Model<ConversationDocument>,
    @InjectModel(Claim.name) private readonly claimModel: Model<ClaimDocument>,
    @InjectModel(User.name) private readonly userModel: Model<UserDocument>,
    private readonly realtimeService: RealtimeService,
    private readonly notificationsService: NotificationsService,
  ) {}

  // ─── Client side ─────────────────────────────────────────────────────────────

  /** Fetches (creating if needed) the client's single support conversation, marking staff messages as read. */
  async getOrCreateForClient(clientId: string) {
    const conversation = await this.findOrCreate(clientId);
    await this.markRead(conversation, 'CLIENT');
    return { data: await this.populated(conversation._id as Types.ObjectId) };
  }

  async clientReact(clientId: string, messageId: string, emoji: string) {
    const conversation = await this.model.findOne({ clientId: new Types.ObjectId(clientId) }).exec();
    if (!conversation) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Conversation introuvable' });
    const populated = await this.toggleReaction(conversation, messageId, clientId, 'CLIENT', emoji);
    return { data: populated };
  }

  async clientSendMessage(clientId: string, content: string) {
    const conversation = await this.findOrCreate(clientId);
    const message = { senderId: new Types.ObjectId(clientId), senderRole: 'CLIENT', content, createdAt: new Date() };
    conversation.messages.push(message as never);
    conversation.lastMessageAt = message.createdAt;
    conversation.lastMessagePreview = content.slice(0, 200);
    conversation.staffUnreadCount += 1;
    await conversation.save();

    const populated = await this.populated(conversation._id as Types.ObjectId);
    this.realtimeService.emitToStaff('messaging:new', { conversationId: String(conversation._id), conversation: populated });
    if (conversation.assignedAgentId) {
      this.realtimeService.emitToUser(String(conversation.assignedAgentId), 'messaging:new', {
        conversationId: String(conversation._id),
        conversation: populated,
      });
    }
    return { data: populated };
  }

  // ─── Staff side ──────────────────────────────────────────────────────────────

  async adminListConversations(query: AdminListConversationsQueryDto) {
    const filter: Record<string, unknown> = {};
    const skip = (query.page - 1) * query.limit;

    if (query.search) {
      const re = new RegExp(query.search.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), 'i');
      const users = await this.userModel.find({ $or: [{ fullName: re }, { email: re }] }, { _id: 1 }).exec();
      filter.clientId = { $in: users.map((u) => u._id) };
    }

    const [items, total] = await Promise.all([
      this.model
        .find(filter)
        .sort({ lastMessageAt: -1, updatedAt: -1 })
        .skip(skip)
        .limit(query.limit)
        .populate('clientId', 'fullName email')
        .populate('assignedAgentId', 'fullName email')
        .select('-messages')
        .exec(),
      this.model.countDocuments(filter).exec(),
    ]);

    return {
      data: items,
      meta: { total, page: query.page, limit: query.limit, totalPages: Math.ceil(total / query.limit) },
    };
  }

  async adminGetConversation(id: string) {
    const conversation = await this.model.findById(id).exec();
    if (!conversation) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Conversation introuvable' });
    await this.markRead(conversation, 'STAFF');
    return { data: await this.populated(conversation._id as Types.ObjectId) };
  }

  async adminSendMessage(id: string, staffId: string, content: string, claimId?: string) {
    const conversation = await this.model.findById(id).exec();
    if (!conversation) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Conversation introuvable' });

    const populated = await this.pushStaffMessage(conversation, staffId, content, claimId);
    return { data: populated };
  }

  async adminReact(conversationId: string, staffId: string, messageId: string, emoji: string) {
    const conversation = await this.model.findById(conversationId).exec();
    if (!conversation) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Conversation introuvable' });
    const populated = await this.toggleReaction(conversation, messageId, staffId, 'STAFF', emoji);
    return { data: populated };
  }

  async adminDeleteConversation(id: string) {
    const conversation = await this.model.findByIdAndDelete(id).exec();
    if (!conversation) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Conversation introuvable' });
  }

  /** Cascade cleanup when a client user is deleted — a client has at most one conversation. */
  async deleteByClientId(clientId: string): Promise<void> {
    await this.model.deleteOne({ clientId: new Types.ObjectId(clientId) }).exec();
  }

  /** When a staff (agent/admin) user is deleted, unassign them from any conversations rather than deleting those conversations — they still belong to the client. */
  async unassignStaff(staffId: string): Promise<void> {
    await this.model
      .updateMany({ assignedAgentId: new Types.ObjectId(staffId) }, { $unset: { assignedAgentId: 1 } })
      .exec();
  }

  /** Admin-initiated conversation: message any client directly, optionally referencing a claim, whether or not a conversation already exists. */
  async adminStartConversation(clientId: string, staffId: string, content: string, claimId?: string) {
    const client = await this.userModel.findById(clientId).exec();
    if (!client || client.role !== 'CLIENT') {
      throw new BadRequestException({ error: 'INVALID_CLIENT', message: "Cet utilisateur n'est pas un client" });
    }
    // Validate before findOrCreate so a rejected request never leaves behind an empty conversation.
    const claimReference = await this.resolveClaimReference(claimId, clientId);

    const conversation = await this.findOrCreate(clientId);
    const populated = await this.pushStaffMessage(conversation, staffId, content, claimId, claimReference);
    return { data: populated };
  }

  // ─── Shared helpers ──────────────────────────────────────────────────────────

  private async resolveClaimReference(claimId: string | undefined, clientId: string): Promise<string | undefined> {
    if (!claimId) return undefined;
    const claim = await this.claimModel.findById(claimId).select('reference clientId').exec();
    if (!claim) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });
    if (String(claim.clientId) !== String(clientId)) {
      throw new BadRequestException({
        error: 'CLAIM_MISMATCH',
        message: "Cette réclamation n'appartient pas à ce client",
      });
    }
    return claim.reference;
  }

  private async pushStaffMessage(
    conversation: ConversationDocument,
    staffId: string,
    content: string,
    claimId?: string,
    resolvedClaimReference?: string,
  ) {
    const claimReference = claimId
      ? (resolvedClaimReference ?? (await this.resolveClaimReference(claimId, String(conversation.clientId))))
      : undefined;

    if (!conversation.assignedAgentId) {
      conversation.assignedAgentId = new Types.ObjectId(staffId);
    }
    const message = {
      senderId: new Types.ObjectId(staffId),
      senderRole: 'STAFF',
      content,
      createdAt: new Date(),
      claimId: claimId ? new Types.ObjectId(claimId) : undefined,
      claimReference,
    };
    conversation.messages.push(message as never);
    conversation.lastMessageAt = message.createdAt;
    conversation.lastMessagePreview = content.slice(0, 200);
    conversation.clientUnreadCount += 1;
    await conversation.save();

    const populated = await this.populated(conversation._id as Types.ObjectId);
    const clientId = String(conversation.clientId);
    const conversationId = String(conversation._id);
    this.realtimeService.emitToUser(clientId, 'messaging:new', { conversationId, conversation: populated });
    this.realtimeService.emitToStaff('messaging:new', { conversationId, conversation: populated });
    await this.notificationsService.enqueue({
      userId: clientId,
      claimId,
      type: 'NEW_MESSAGE',
      title: claimReference ? `Nouveau message — ${claimReference}` : 'Nouveau message de la STB',
      body: content.slice(0, 150),
    });
    return populated;
  }

  /** Toggles a user's reaction on a message: same emoji again removes it, a different emoji replaces it. */
  private async toggleReaction(
    conversation: ConversationDocument,
    messageId: string,
    userId: string,
    role: 'CLIENT' | 'STAFF',
    emoji: string,
  ) {
    const message = conversation.messages.find((m) => String(m._id) === messageId);
    if (!message) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Message introuvable' });

    const existingIndex = message.reactions.findIndex((r) => String(r.userId) === userId);
    if (existingIndex !== -1 && message.reactions[existingIndex].emoji === emoji) {
      message.reactions.splice(existingIndex, 1);
    } else if (existingIndex !== -1) {
      message.reactions[existingIndex].emoji = emoji;
    } else {
      message.reactions.push({ emoji, userId: new Types.ObjectId(userId), role } as never);
    }
    conversation.markModified('messages');
    await conversation.save();

    const populated = await this.populated(conversation._id as Types.ObjectId);
    const conversationId = String(conversation._id);
    this.realtimeService.emitToUser(String(conversation.clientId), 'messaging:reaction', { conversationId, conversation: populated });
    this.realtimeService.emitToStaff('messaging:reaction', { conversationId, conversation: populated });
    return populated;
  }

  private async findOrCreate(clientId: string): Promise<ConversationDocument> {
    const existing = await this.model.findOne({ clientId: new Types.ObjectId(clientId) }).exec();
    if (existing) return existing;
    return this.model.create({ clientId: new Types.ObjectId(clientId), messages: [] });
  }

  private async markRead(conversation: ConversationDocument, readerRole: 'CLIENT' | 'STAFF') {
    const targetSenderRole = readerRole === 'CLIENT' ? 'STAFF' : 'CLIENT';
    let changed = false;
    for (const m of conversation.messages) {
      if (m.senderRole === targetSenderRole && !m.readAt) {
        m.readAt = new Date();
        changed = true;
      }
    }
    if (readerRole === 'CLIENT' && conversation.clientUnreadCount !== 0) {
      conversation.clientUnreadCount = 0;
      changed = true;
    }
    if (readerRole === 'STAFF' && conversation.staffUnreadCount !== 0) {
      conversation.staffUnreadCount = 0;
      changed = true;
    }
    if (!changed) return;
    await conversation.save();

    const otherPartyId =
      readerRole === 'CLIENT'
        ? String(conversation.assignedAgentId ?? '')
        : String(conversation.clientId);
    if (readerRole === 'CLIENT') {
      this.realtimeService.emitToStaff('messaging:read', { conversationId: String(conversation._id) });
    } else if (otherPartyId) {
      this.realtimeService.emitToUser(otherPartyId, 'messaging:read', { conversationId: String(conversation._id) });
    }
  }

  private populated(id: Types.ObjectId) {
    return this.model
      .findById(id)
      .populate('clientId', 'fullName email')
      .populate('assignedAgentId', 'fullName email')
      .exec();
  }
}
