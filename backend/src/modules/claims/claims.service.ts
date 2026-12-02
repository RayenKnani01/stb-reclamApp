import {
  BadRequestException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { Claim, ClaimDocument } from './schemas/claim.schema';
import { CreateClaimDto, ListClaimsQueryDto, RateClaimDto, UpdateClaimDto } from './dto/claim.dto';
import { AiService } from '../ai/ai.service';
import { WorkflowService } from '../workflow/workflow.service';
import { NotificationsService } from '../notifications/notifications.service';
import { RealtimeService } from '../realtime/realtime.service';

const SLA_HOURS: Record<string, number> = { HIGH: 24, MEDIUM: 72, LOW: 168 };

@Injectable()
export class ClaimsService {
  constructor(
    @InjectModel(Claim.name) private readonly claimModel: Model<ClaimDocument>,
    private readonly aiService: AiService,
    private readonly workflowService: WorkflowService,
    private readonly notificationsService: NotificationsService,
    private readonly realtimeService: RealtimeService,
  ) {}

  async list(userId: string, q: ListClaimsQueryDto) {
    const filter: Record<string, unknown> = { clientId: new Types.ObjectId(userId) };
    if (q.status) filter.status = q.status;
    if (q.category) filter.category = q.category;
    if (q.search) filter.$text = { $search: q.search };

    const skip = (q.page - 1) * q.limit;
    const sort: Record<string, 1 | -1> = { [q.sortBy]: q.sortOrder === 'asc' ? 1 : -1 };

    const [items, total] = await Promise.all([
      this.claimModel
        .find(filter)
        .sort(sort)
        .skip(skip)
        .limit(q.limit)
        .populate('assignedAgentId', 'fullName')
        .exec(),
      this.claimModel.countDocuments(filter).exec(),
    ]);

    return {
      data: items,
      meta: { total, page: q.page, limit: q.limit, totalPages: Math.ceil(total / q.limit) },
    };
  }

  async create(userId: string, dto: CreateClaimDto) {
    const reference = await this.generateReference();
    // Category and priority are always AI-determined server-side — never trust a client-supplied value.
    const prediction = await this.aiService.predict({ title: dto.title, description: dto.description });
    const { category, suggestedPriority: priority } = prediction;
    const slaDeadline = new Date(Date.now() + (SLA_HOURS[priority] ?? 72) * 3600 * 1000);

    const claim = await this.claimModel.create({
      ...dto,
      reference,
      category,
      priority,
      slaDeadline,
      aiPrediction: {
        category: prediction.category,
        confidence: prediction.confidence,
        suggestedPriority: prediction.suggestedPriority,
        priorityScore: prediction.priorityScore,
      },
      clientId: new Types.ObjectId(userId),
      status: 'SOUMISE',
    });

    await this.workflowService.initialize(String(claim._id), userId);
    await this.notificationsService.enqueue({
      userId,
      claimId: String(claim._id),
      type: 'CLAIM_SUBMITTED',
      title: 'Réclamation soumise',
      body: `Votre réclamation ${reference} a bien été enregistrée.`,
    });
    this.realtimeService.emitToUser(userId, 'claim:created', claim);
    return { data: claim, message: 'Réclamation créée avec succès' };
  }

  async findOne(userId: string, role: string, id: string) {
    const claim = await this.claimModel
      .findById(id)
      .populate('assignedAgentId', 'fullName')
      .exec();
    if (!claim) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });

    const isOwner = String(claim.clientId) === userId;
    if (!isOwner && role === 'CLIENT') {
      throw new ForbiddenException({ error: 'FORBIDDEN', message: 'Accès refusé' });
    }
    return { data: claim };
  }

  async predict(dto: { title: string; description: string }) {
    return { data: await this.aiService.predict(dto) };
  }

  async workflow(id: string) {
    return { data: await this.workflowService.history(id) };
  }

  async rate(userId: string, id: string, dto: RateClaimDto) {
    const claim = await this.claimModel.findById(id).exec();
    if (!claim) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });
    if (String(claim.clientId) !== userId) {
      throw new ForbiddenException({ error: 'FORBIDDEN', message: 'Accès refusé' });
    }
    if (!['RESOLUE', 'CLOTUREE'].includes(claim.status)) {
      throw new BadRequestException({
        error: 'INVALID_STATUS',
        message: 'La réclamation doit être résolue ou clôturée pour être évaluée',
      });
    }
    claim.rating = dto.rating;
    claim.ratingComment = dto.comment;
    await claim.save();
    this.realtimeService.emitToUser(userId, 'claim:updated', claim);
    return { data: claim, message: 'Merci pour votre évaluation' };
  }

  async updateClaim(userId: string, id: string, dto: UpdateClaimDto) {
    const claim = await this.claimModel.findById(id).exec();
    if (!claim) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });
    if (String(claim.clientId) !== userId) {
      throw new ForbiddenException({ error: 'FORBIDDEN', message: 'Accès refusé' });
    }
    // Only allow updates if claim is still pending
    if (!['SOUMISE', 'EN_ATTENTE'].includes(claim.status)) {
      throw new BadRequestException({
        error: 'INVALID_STATUS',
        message: 'Seules les réclamations en attente peuvent être modifiées',
      });
    }

    Object.assign(claim, dto);

    // Content changed — category and priority are always AI-determined, never client-supplied, so re-classify.
    if (dto.title !== undefined || dto.description !== undefined) {
      const prediction = await this.aiService.predict({ title: claim.title, description: claim.description });
      claim.category = prediction.category;
      claim.priority = prediction.suggestedPriority;
      claim.slaDeadline = new Date(Date.now() + (SLA_HOURS[prediction.suggestedPriority] ?? 72) * 3600 * 1000);
      claim.aiPrediction = {
        category: prediction.category,
        confidence: prediction.confidence,
        suggestedPriority: prediction.suggestedPriority,
        priorityScore: prediction.priorityScore,
      };
    }

    await claim.save();
    this.realtimeService.emitToUser(userId, 'claim:updated', claim);
    return { data: claim, message: 'Réclamation mise à jour' };
  }

  async deleteClaim(userId: string, id: string) {
    const claim = await this.claimModel.findById(id).exec();
    if (!claim) throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });
    if (String(claim.clientId) !== userId) {
      throw new ForbiddenException({ error: 'FORBIDDEN', message: 'Accès refusé' });
    }
    // Only allow deletion if claim is still pending
    if (!['SOUMISE', 'EN_ATTENTE'].includes(claim.status)) {
      throw new BadRequestException({
        error: 'INVALID_STATUS',
        message: 'Seules les réclamations en attente peuvent être supprimées',
      });
    }

    await this.claimModel.findByIdAndDelete(id).exec();
    this.realtimeService.emitToUser(userId, 'claim:deleted', { id });
    return { message: 'Réclamation supprimée' };
  }

  private async generateReference(): Promise<string> {
    const today = new Date();
    const ymd = today.toISOString().slice(0, 10).replace(/-/g, '');
    const prefix = `STB-${ymd}-`;
    const count = await this.claimModel
      .countDocuments({ reference: { $regex: `^${prefix}` } })
      .exec();
    return `${prefix}${String(count + 1).padStart(4, '0')}`;
  }
}
