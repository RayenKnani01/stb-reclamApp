import { Injectable } from '@nestjs/common';
import { RealtimeGateway } from './realtime.gateway';

/**
 * Thin wrapper around the gateway's socket.io server so other services can
 * push events without depending on socket.io types directly.
 */
@Injectable()
export class RealtimeService {
  constructor(private readonly gateway: RealtimeGateway) {}

  emitToUser(userId: string, event: string, payload: unknown): void {
    this.gateway.server?.to(`user:${userId}`).emit(event, payload);
  }

  /** All connected ADMIN/AGENT sockets — used for staff-facing inbox live-updates. */
  emitToStaff(event: string, payload: unknown): void {
    this.gateway.server?.to('staff').emit(event, payload);
  }
}
