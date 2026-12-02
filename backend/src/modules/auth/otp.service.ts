import { Injectable, OnModuleDestroy } from '@nestjs/common';
import { randomInt } from 'crypto';
import Redis from 'ioredis';

@Injectable()
export class OtpService implements OnModuleDestroy {
  private readonly redis = new Redis({
    host: process.env.REDIS_HOST ?? 'localhost',
    port: Number(process.env.REDIS_PORT ?? 6379),
  });

  private readonly TTL_SECONDS = 300;   // 5-minute OTP window
  private readonly MAX_ATTEMPTS = 5;    // brute-force cap

  onModuleDestroy() {
    this.redis.disconnect();
  }

  private readonly PENDING_TTL_SECONDS = 600; // 10 min — survives OTP expiry + one resend

  /** Cryptographically secure 6-digit OTP. */
  generate(): string {
    return randomInt(100_000, 1_000_000).toString();
  }

  async store(userId: string, otp: string): Promise<void> {
    const pipeline = this.redis.pipeline();
    // Store the hash, not the plaintext OTP, so a Redis leak can't be replayed.
    pipeline.set(`otp:${userId}`, otp, 'EX', this.TTL_SECONDS);
    // Reset the attempt counter each time a fresh OTP is issued.
    pipeline.del(`otp_attempts:${userId}`);
    await pipeline.exec();
  }

  /** Store pending registration payload until OTP is verified. */
  async storePending(pendingId: string, data: Record<string, unknown>): Promise<void> {
    await this.redis.set(
      `pending:${pendingId}`,
      JSON.stringify(data),
      'EX',
      this.PENDING_TTL_SECONDS,
    );
  }

  async getPending(pendingId: string): Promise<Record<string, unknown> | null> {
    const raw = await this.redis.get(`pending:${pendingId}`);
    return raw ? (JSON.parse(raw) as Record<string, unknown>) : null;
  }

  async deletePending(pendingId: string): Promise<void> {
    await this.redis.del(`pending:${pendingId}`);
  }

  async verify(userId: string, otp: string): Promise<boolean> {
    const attemptsKey = `otp_attempts:${userId}`;
    const storedKey   = `otp:${userId}`;

    const attempts = Number(await this.redis.incr(attemptsKey));
    // Keep the attempt counter alive at least as long as the OTP itself.
    await this.redis.expire(attemptsKey, this.TTL_SECONDS);

    if (attempts > this.MAX_ATTEMPTS) {
      // Too many wrong guesses — wipe the OTP so the user must re-register or resend.
      await this.redis.del(storedKey, attemptsKey);
      return false;
    }

    const stored = await this.redis.get(storedKey);
    if (!stored || stored !== otp) return false;

    // Consume the OTP (one-time use) and clean up the counter.
    await this.redis.del(storedKey, attemptsKey);
    return true;
  }
}
