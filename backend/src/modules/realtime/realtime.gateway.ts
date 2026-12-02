import { Logger } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import {
  OnGatewayConnection,
  OnGatewayDisconnect,
  OnGatewayInit,
  WebSocketGateway,
  WebSocketServer,
} from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';

/**
 * Single app-wide gateway. Clients authenticate with the same JWT access
 * token used for REST calls. Auth runs as socket.io connection middleware
 * (installed in afterInit) so an invalid/missing token rejects the handshake
 * itself — the client gets `connect_error`, never a `connect` — instead of
 * connecting and being kicked a moment later. Authenticated sockets join a
 * `user:<id>` room so services can push events via RealtimeService without
 * tracking socket ids themselves.
 */
@WebSocketGateway({
  cors: {
    origin: process.env.CORS_ORIGIN ?? '*',
    credentials: (process.env.CORS_ORIGIN ?? '*') !== '*',
  },
})
export class RealtimeGateway implements OnGatewayInit, OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer() server: Server;

  private readonly logger = new Logger(RealtimeGateway.name);

  constructor(private readonly jwtService: JwtService) {}

  afterInit(server: Server) {
    server.use((socket: Socket, next) => {
      this.authenticate(socket)
        .then(() => next())
        .catch((err: Error) => {
          this.logger.warn(`WebSocket auth failed for socket ${socket.id}: ${err.message}`);
          next(err);
        });
    });
  }

  handleConnection(client: Socket) {
    this.logger.log(`Client connected: user ${client.data.userId} (socket ${client.id})`);
  }

  handleDisconnect(client: Socket) {
    if (client.data?.userId) {
      this.logger.log(`Client disconnected: user ${client.data.userId} (socket ${client.id})`);
    }
  }

  private async authenticate(client: Socket): Promise<void> {
    const token = this.extractToken(client);
    if (!token) throw new Error('No token provided');

    const payload = await this.jwtService.verifyAsync<{ sub: string; role?: string }>(token, {
      secret: process.env.JWT_ACCESS_SECRET,
    });

    client.data.userId = payload.sub;
    client.data.role = payload.role;
    await client.join(`user:${payload.sub}`);
    if (payload.role === 'ADMIN' || payload.role === 'AGENT') {
      await client.join('staff');
    }
  }

  private extractToken(client: Socket): string | undefined {
    const fromAuth = client.handshake.auth?.token as string | undefined;
    if (fromAuth) return fromAuth;

    const header = client.handshake.headers.authorization;
    if (header?.startsWith('Bearer ')) return header.slice(7);

    return client.handshake.query?.token as string | undefined;
  }
}
