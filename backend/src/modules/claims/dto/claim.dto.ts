import { Type } from 'class-transformer';
import {
  IsArray,
  IsIn,
  IsInt,
  IsOptional,
  IsString,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';

export class CreateClaimDto {
  @IsString() @MaxLength(150) title: string;
  @IsString() @MinLength(20) @MaxLength(2000) description: string;
  @IsOptional() @IsString() subCategory?: string;
  @IsOptional() @IsArray() attachments?: unknown[];
}

export class UpdateClaimDto {
  @IsOptional() @IsString() @MaxLength(150) title?: string;
  @IsOptional() @IsString() @MinLength(20) @MaxLength(2000) description?: string;
  @IsOptional() @IsString() subCategory?: string;
  @IsOptional() @IsArray() attachments?: unknown[];
}

export class PredictClaimDto {
  @IsString() title: string;
  @IsString() description: string;
}

export class RateClaimDto {
  @IsInt() @Min(1) @Max(5) rating: number;
  @IsOptional() @IsString() comment?: string;
}

export class ListClaimsQueryDto {
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) page = 1;
  @IsOptional() @Type(() => Number) @IsInt() @Min(1) @Max(100) limit = 20;
  @IsOptional() @IsString() status?: string;
  @IsOptional() @IsString() category?: string;
  @IsOptional() @IsString() search?: string;
  @IsOptional() @IsString() sortBy = 'createdAt';
  @IsOptional() @IsIn(['asc', 'desc']) sortOrder: 'asc' | 'desc' = 'desc';
}
