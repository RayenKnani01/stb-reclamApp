import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  ArrayMinSize,
  IsArray,
  IsBoolean,
  IsIn,
  IsInt,
  IsMongoId,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
} from 'class-validator';
import { CLAIM_STATUSES, ClaimStatus } from '../../claims/schemas/claim.schema';

const ROLES = ['CLIENT', 'AGENT', 'ADMIN'] as const;

export class AdminListClaimsQueryDto {
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) page = 1;
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) @Max(100) limit = 20;
  @IsOptional() @IsString() status?: string;
  @IsOptional() @IsString() category?: string;
  @IsOptional() @IsString() priority?: string;
  @IsOptional() @IsMongoId() assignedAgentId?: string;
  @IsOptional() @IsString() search?: string;
  @IsOptional() @IsString() sortBy = 'createdAt';
  @IsOptional() @IsIn(['asc', 'desc']) sortOrder: 'asc' | 'desc' = 'desc';
}

export class TransitionClaimDto {
  @IsIn(CLAIM_STATUSES) status: ClaimStatus;
  @IsOptional() @IsString() @MaxLength(500) comment?: string;
}

export class AssignClaimDto {
  @IsMongoId() agentId: string;
}

export class AdminListUsersQueryDto {
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) page = 1;
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) @Max(100) limit = 20;
  @IsOptional() @IsString() search?: string;
  @IsOptional() @IsIn(ROLES) role?: string;
}

export class UpdateUserRoleDto {
  @IsIn(ROLES) role: string;
}

export class UpdateUserStatusDto {
  @IsBoolean() isActive: boolean;
}

export class BroadcastNotificationDto {
  /** Omit both userId and userIds to broadcast to every active client. */
  @IsOptional() @IsMongoId() userId?: string;
  @IsOptional() @IsArray() @ArrayMinSize(1) @ArrayMaxSize(500) @IsMongoId({ each: true }) userIds?: string[];
  @IsString() @MaxLength(150) title: string;
  @IsString() @MaxLength(1000) body: string;
}

export class AdminListSessionsQueryDto {
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) page = 1;
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) @Max(100) limit = 20;
}
