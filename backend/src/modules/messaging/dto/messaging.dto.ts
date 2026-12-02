import { Type } from 'class-transformer';
import { IsIn, IsInt, IsMongoId, IsOptional, IsString, Max, MaxLength, Min, MinLength } from 'class-validator';

/** Fixed, Messenger-style reaction set — kept small and controlled rather than free-form emoji. */
export const REACTION_EMOJIS = ['👍', '❤️', '😆', '😮', '😢', '😡'] as const;

export class SendMessageDto {
  @IsString() @MinLength(1) @MaxLength(2000) content: string;
  @IsOptional() @IsMongoId() claimId?: string;
}

export class ReactToMessageDto {
  @IsIn(REACTION_EMOJIS) emoji: string;
}

export class AdminListConversationsQueryDto {
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) page = 1;
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) @Max(100) limit = 20;
  @IsOptional() @IsString() search?: string;
}

export class AdminStartConversationDto {
  @IsMongoId() clientId: string;
  @IsString() @MinLength(1) @MaxLength(2000) content: string;
  @IsOptional() @IsMongoId() claimId?: string;
}
