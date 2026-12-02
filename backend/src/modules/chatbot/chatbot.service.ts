import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { Model, Types } from 'mongoose';
import { AiService } from '../ai/ai.service';
import { RealtimeService } from '../realtime/realtime.service';
import {
  ChatSession,
  ChatSessionDocument,
} from './schemas/chat-session.schema';

/** How many prior turns to send as conversation context to the LLM. */
const HISTORY_WINDOW = 10;

@Injectable()
export class ChatbotService {
  constructor(
    @InjectModel(ChatSession.name)
    private readonly model: Model<ChatSessionDocument>,
    private readonly aiService: AiService,
    private readonly realtimeService: RealtimeService,
  ) {}

  /**
   * Pushes each Gemini token to the client as a `chatbot:chunk` WebSocket
   * event as it arrives, then a `chatbot:done` event once the reply is
   * fully written to the session. The HTTP response still resolves with
   * the full reply for clients that aren't listening on the socket.
   */
  async message(userId: string, message: string) {
    const session = await this.getOrCreate(userId);
    const sessionId = String(session._id);
    const history = session.messages.slice(-HISTORY_WINDOW).map((m) => ({
      role: m.role,
      content: m.content,
    }));
    session.messages.push({ role: 'user', content: message, timestamp: new Date() });

    const reply = await this.aiService.chat(history, message, (chunk) => {
      this.realtimeService.emitToUser(userId, 'chatbot:chunk', { sessionId, chunk });
    });

    session.messages.push({ role: 'assistant', content: reply, timestamp: new Date() });
    await session.save();
    this.realtimeService.emitToUser(userId, 'chatbot:done', { sessionId, reply });
    return { data: { reply, sessionId: session._id } };
  }

  async history(userId: string) {
    const session = await this.getOrCreate(userId);
    return { data: session.messages.slice(-50) };
  }

  async clear(userId: string) {
    await this.model
      .updateOne({ userId: new Types.ObjectId(userId) }, { messages: [] })
      .exec();
    return { message: 'Session réinitialisée' };
  }

  private async getOrCreate(userId: string) {
    const uid = new Types.ObjectId(userId);
    return (
      (await this.model.findOne({ userId: uid }).exec()) ??
      (await this.model.create({ userId: uid, messages: [] }))
    );
  }
}
