import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { WorkflowEvent, WorkflowEventDocument } from './schemas/workflow-event.schema';
import { Claim, ClaimDocument, ClaimStatus } from '../claims/schemas/claim.schema';
import { RealtimeService } from '../realtime/realtime.service';

/** Allowed state transitions for the claim workflow state machine. */
const TRANSITIONS: Record<string, string[]> = {
  SOUMISE: ['EN_ATTENTE'],
  EN_ATTENTE: ['EN_COURS', 'EN_ESCALADE', 'REJETEE'],
  EN_COURS: ['RESOLUE', 'EN_ESCALADE'],
  EN_ESCALADE: ['EN_COURS', 'RESOLUE'],
  RESOLUE: ['CLOTUREE', 'EN_COURS'],
  CLOTUREE: [],
  REJETEE: [],
};

@Injectable()
export class WorkflowService {
  constructor(
    @InjectModel(WorkflowEvent.name)
    private readonly eventModel: Model<WorkflowEventDocument>,
    @InjectModel(Claim.name)
    private readonly claimModel: Model<ClaimDocument>,
    private readonly realtimeService: RealtimeService,
  ) {}

  canTransition(from: string, to: string): boolean {
    return (TRANSITIONS[from] ?? []).includes(to);
  }

  nextStatuses(from: string): string[] {
    return TRANSITIONS[from] ?? [];
  }

  async initialize(claimId: string, actorId?: string) {
    return this.record(claimId, null, 'SOUMISE', actorId, 'Réclamation soumise');
  }

  /**
   * Validates and applies a status transition: updates the Claim document
   * itself (this used to be a TODO — claims could never move past SOUMISE
   * through any exposed API), records the workflow event, and pushes
   * real-time updates to both the acting agent/admin and the claim's owner.
   */
  async transition(
    claimId: string,
    to: string,
    actorId?: string,
    comment?: string,
  ) {
    const claim = await this.claimModel.findById(claimId).exec();
    if (!claim) {
      throw new NotFoundException({ error: 'NOT_FOUND', message: 'Réclamation introuvable' });
    }

    const from = claim.status;
    if (!this.canTransition(from, to)) {
      throw new BadRequestException({
        error: 'INVALID_TRANSITION',
        message: `Transition non autorisée: ${from} → ${to}`,
      });
    }

    claim.status = to as ClaimStatus;
    if (['RESOLUE', 'CLOTUREE', 'REJETEE'].includes(to)) {
      claim.closedAt = new Date();
    }
    await claim.save();

    const event = await this.record(claimId, from, to, actorId, comment);

    const ownerId = String(claim.clientId);
    this.realtimeService.emitToUser(ownerId, 'claim:updated', claim);
    this.realtimeService.emitToUser(ownerId, 'claim:workflow', event);
    if (actorId && actorId !== ownerId) {
      this.realtimeService.emitToUser(actorId, 'claim:workflow', event);
    }

    return claim;
  }

  async history(claimId: string) {
    return this.eventModel
      .find({ claimId: new Types.ObjectId(claimId) })
      .sort({ timestamp: 1 })
      .exec();
  }

  async deleteByClaimId(claimId: string) {
    await this.eventModel.deleteMany({ claimId: new Types.ObjectId(claimId) }).exec();
  }

  private async record(
    claimId: string,
    from: string | null,
    to: string,
    actorId?: string,
    comment?: string,
  ) {
    return this.eventModel.create({
      claimId: new Types.ObjectId(claimId),
      actorId: actorId ? new Types.ObjectId(actorId) : undefined,
      fromStatus: from ?? undefined,
      toStatus: to,
      comment,
      timestamp: new Date(),
    });
  }

  // TODO: SLA scheduler — Bull cron every 30min; escalate claims past slaDeadline - 20% buffer
}
